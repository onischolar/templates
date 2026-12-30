#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  show: oni-figures
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let units(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  let font=("Libertinus Serif","Linux Libertine O")+latin-serif
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:font,size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.75cm,all:true),justify:true,leading:3.63pt,spacing:3pt)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:3pt,sticky:true)
  show heading.where(level:1):set text(weight:"bold",style:"normal")
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"normal")
  show heading.where(level:4):set heading(numbering:none)
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2.9pt,spacing:3pt)
  show figure.caption:it=>context{
    let body=[#if it.numbering!=none{strong[#it.supplement #it.counter.display(it.numbering):];h(.35em)}#it.body]
    block(width:100%,sticky:it.position==top,layout(size=>if measure(body).width<=size.width{align(center,body)}else{body}))
  }
  show table:set text(size:9pt)
  show table.cell:set par(leading:2.2pt,spacing:2pt,first-line-indent:0pt)
  set table(inset:(x:3pt,y:3pt))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2.2pt,spacing:3pt,first-line-indent:0pt)
  let section(title,v)=if has(v){heading(numbering:none,title);v}
  let decl(title,v)=block(width:100%,above:12pt,below:3pt,text(size:10pt,[#strong(title): #v]))
  let safe(p,q)=if named{s(p)}else{s(q)}
  let references()={
    if has(s("bibliography")){section([References],render-bib(s("bibliography"),size:10pt,leading:2.9pt,entry-spacing:2pt))}
    else if has(s("bib_manual")){section([References],s("bib_manual"))}
  }
  let separate(title,v)={
    set par(first-line-indent:0pt,justify:false)
    heading(numbering:none,title)
    if meta.title!=""{block(strong(meta.title))}
    if named and authors.len()>0{block(authors.map(a=>a.name).join(", "))}
    if has(v){v}
  }
  let support()={
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    section([Supplementary Materials],s("supplementary"))
  }
  if mode=="cover-letter"{separate([Cover Letter],if named{s("cover-letter")}else{none});return}
  if mode=="novelty"{separate([Statement of Novelty],s("novelty-statement"));return}
  if mode=="supplement"{support();references();return}
  {
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    block(text(size:9pt,weight:"bold",if g("article_type",d:"research")=="review"{[REVIEW]}else{[ARTICLE]}))
    v(12pt)
    block(sticky:true,text(size:14pt,weight:"bold",meta.title))
    if named and authors.len()>0{
      v(12pt)
      block(sticky:true,text(size:11pt,weight:"bold",authors.map(a=>{
        let marks=units(a).map(u=>str(all-units.position(x=>x==u)+1)).join(",")
        let sig=marks+(if a.at("corresponding",default:false){"*"}else{""})+(if a.at("equal_contribution",default:false){"#"}else{""})
        [#a.name#if sig!=""{super(sig)}]
      }).join(", ",last:" and ")))
      v(10pt)
      for (i,u) in all-units.enumerate(){block(text(size:9pt,[#super(str(i+1))#u]))}
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        block(text(size:9pt,[*Corresponding Author:* #a.name #if has(a.at("email",default:"")){[. Email: #link("mailto:"+a.email,a.email)]}]))
      }
      if authors.any(a=>a.at("equal_contribution",default:false)){block(text(size:9pt,[#super("#") These authors contributed equally to this work.]))}
      for a in authors{
        for (k,label) in (("present_address","Current address"),("address","Postal address"),("note","Author note"),("orcid","ORCID")){
          let v=a.at(k,default:"")
          if has(v) and v not in units(a){block(text(size:9pt,[#a.name — #label: #v]))}
        }
      }
      for k in ("title-note","author-note","present-address"){if has(s(k)){block(text(size:9pt,s(k)))}}
    }
    v(10pt)
  }
  let lines=mode=="main" and g("line_numbers",d:true)
  set par.line(numbering:n=>text(size:6pt,str(n)),numbering-scope:"document",number-margin:right,number-align:right,number-clearance:14pt) if lines
  {
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:2.91pt,spacing:3pt)
    if has(s("abstract")){block([*ABSTRACT:* #s("abstract")])}
    if meta.keywords_list.len()>0{block(above:10pt,[*KEYWORDS:* #meta.keywords_list.join("; ")])}
  }
  v(12pt)
  slots.body
  if named{
    decl([Acknowledgement],if has(s("acknowledgements")){s("acknowledgements")}else if g("ack_none",d:false){[Not applicable.]}else{[]})
    decl([Funding Statement],if has(s("funding")){s("funding")}else if g("funding_none",d:false){[The author(s) received no specific funding for this study.]}else{[]})
    if authors.len()!=1 or has(s("credit")) or has(s("author-contributions")){decl([Author Contributions],[#s("credit") #s("author-contributions")])}
  }
  let data=safe("data-availability","data-availability-blind")
  let eth=safe("ethics","ethics-blind")
  let conflict=safe("competing-interests","competing-interests-blind")
  decl([Availability of Data and Materials],if has(data){data}else{[]})
  decl([Ethics Approval],if has(eth){eth}else if g("ethics_na",d:false){[Not applicable.]}else{[]})
  if has(safe("consent","consent-blind")){decl([Informed Consent],safe("consent","consent-blind"))}
  decl([Conflicts of Interest],if has(conflict){conflict}else if g("conflicts_none",d:false){[The author(s) declare(s) no conflicts of interest to report regarding the present study.]}else{[]})
  if has(safe("ai-declaration","ai-declaration-blind")){decl([Use of Artificial Intelligence],safe("ai-declaration","ai-declaration-blind"))}
  if has(s("supplementary")){decl([Supplementary Materials],[Supplementary materials are supplied separately.])}
  section([Glossary],s("glossary"))
  if has(s("appendix")){
    let d=s("appendix")
    let items=if d.func()==[].func(){d.children}else{(d,)}
    let a=0
    counter(heading).update(0)
    set heading(numbering:(..args)=>{let n=args.pos();if n.len()==1{[Appendix #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    for p in items{
      if p.func()==heading and p.depth==1{a+=1;counter(math.equation).update(0);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);p}
      else{
        let i=calc.max(a,1)
        set figure(numbering:n=>numbering("A1",i,n))
        set math.equation(numbering:n=>[(#numbering("A1",i,n))])
        p
      }
    }
  }
  references()
  if mode=="complete" and has(s("supplementary")){pagebreak(weak:true);support()}
  if mode=="complete"{
    if named and has(s("cover-letter")){pagebreak(weak:true);separate([Cover Letter],s("cover-letter"))}
    if has(s("novelty-statement")){pagebreak(weak:true);separate([Statement of Novelty],s("novelty-statement"))}
  }else{
    if named and has(s("cover-letter")){block(emph[Cover letter is supplied separately.])}
    if has(s("novelty-statement")){block(emph[Statement of novelty is supplied separately.])}
  }
}
