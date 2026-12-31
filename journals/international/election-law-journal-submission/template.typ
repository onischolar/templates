#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show image.where(alt:none):set image(alt:"Description not supplied.")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
  let sect(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(left,strong(text(size:14pt,meta.title))))}
  let identity()=if named{
    set par(leading:3.8pt,spacing:6pt)
    for a in authors{
      block([#strong(a.name)#if a.affiliation_list.len()>0{[, #a.affiliation_list.map(u=>u.name).filter(has).join("; ")]}])
      let contacts=("address","email","phone","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has).dedup()
      if contacts.len()>0{block(contacts.join("; "))}
    }
    let a=authors.find(p=>p.at("corresponding",default:false) and has(p.at("email",default:"")))
    if a==none{a=authors.find(p=>has(p.at("email",default:"")))}
    if a!=none{block([Correspondence: #a.name, #a.email#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("phone",default:"")){[, #a.phone]}])}
    sect("Contact details","contact-details");sect("Author note","author-note")
  }
  let abstract()={
    if present("abstract") or has(g("trial_registration")) or present("trial-registration"){
      heading[Abstract];s("abstract")
      if has(g("trial_registration")){parbreak();[Trial registration: #g("trial_registration")]}
      if present("trial-registration"){parbreak();s("trial-registration")}
      parbreak()
    }
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let statements()={
    if named{
      sect("Acknowledgments","acknowledgements")
      heading[Author Contributions];s("author-contributions");parbreak()
    }
    heading[Statements and Declarations]
    for (l,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding","funding"),("Data availability","data-availability")){
      heading(level:2,l)
      let v=if k=="funding"{if named{s(k)}else{none}}else{s(if named{k}else{k+"-blind"})}
      if has(v){v}
      else if named and k=="conflicts"{if g("no_competing_interests",d:false){[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}}
      else if named and k=="funding"{if g("no_funding",d:false){[No funding was received.]}}
      else if k not in ("funding","conflicts"){[Not applicable]}
      parbreak()
    }
    sect("AI disclosure",if named{"ai-use"}else{"ai-use-blind"})
  }
  let appendix()=if present("appendix"){context{
    let h=counter(heading).get();counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):x=>{
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);x
    }
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]}
    c;counter(heading).update(h)
  }}
  let refs()=if present("bibliography") or present("bib_manual"){
    heading[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let art()={s("tables");s("figures");sect("Additional figure captions","figure-legends");sect("Additional table notes","table-legends")}
  if mode=="title"{title();identity();statements();return}
  if mode=="cover"{title();if named{identity();sect("Cover letter","cover-letter")};return}
  if mode=="supplement"{heading[Supplementary material];s("supplement");s("supplementary");return}
  title();identity();abstract()
  s("body");art();sect("Additional notes","notes")
  if mode=="complete" or named{statements()}else if ("ethics-blind","consent-participate-blind","consent-publication-blind","conflicts-blind","data-availability-blind","ai-use-blind").any(present){block([Statements and declarations are supplied on the separate title page.])}
  refs();appendix()
  if mode=="complete"{sect("Supplementary material","supplement");s("supplementary");if named{sect("Cover letter","cover-letter")}}
  else{if present("supplement") or present("supplementary"){block([Supplementary material is supplied separately.])};if named and present("cover-letter"){block([Cover letter is supplied separately.])}}
}
