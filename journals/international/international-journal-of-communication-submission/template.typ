#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show link:l=>if type(l.dest)==str{let shown=number-text(l.body);if shown==l.dest or l.dest=="mailto:"+shown{l.body}else{[#l.body (#l.dest)]}}else{l}
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show: oni-figures
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let note(t,k)=if available(k){footnote([#t: #s(k)])}
  let other-title-notes()=if named{
    for (lab,k) in (("Conflicts of interest","conflicts"),("Institutional review board / ethics approval","ethics"),("AI use disclosure","ai-declaration")){note(lab,k)}
    if people.len()==0{note("Funding for this manuscript","funding")}
  }
  let title(with-notes:false,blind-notes:false)=if has(meta.title){
    block(width:100%,sticky:true,below:15.6pt,align(center,[#strong(meta.title)#if with-notes{other-title-notes()}#if blind-notes and not named{for (lab,k) in (("Ethics approval","ethics-blind"),("Conflicts of interest","conflicts-blind"),("AI use disclosure","ai-declaration-blind")){note(lab,k)}}]))
  }
  let author-info()=if named{
    set par(first-line-indent:0pt)
    for (i,a) in people.enumerate(){
      block(width:100%,sticky:true,[#strong(a.name)#if i==0{note("Funding for this manuscript","funding")}])
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,v) in (("Department",a.at("department",default:"")),("Location",a.at("location",default:"")),("Position",a.at("position",default:"")),("Address",a.at("address",default:"")),("Present address",a.at("present_address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Author note",a.at("note",default:""))){if has(v){block([#lab: #v])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Correspondence details","contact-details")
    sect("Present address details","present-address")
    sect("Author profile","author-biography")
    sect("Acknowledgments","acknowledgements")
    sect("Author contributions","author-contributions")
    sect("Author note","author-note")
    sect("Consent to participate","consent-participate")
    sect("Consent for publication","consent-publication")
    sect("Permissions","permissions")
  }
  let abstract()={
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    let material=s("appendix")
    let parts=material.at("children",default:(material,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:parts.len())
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation,heading){counter(c).update(0)}
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        if cuts.len()==0{heading([])}
        parts.slice(start,stop).join()
      }
    }
  }
  let data()=if named{sect("Data availability","data-availability")}else{sect("Data availability","data-availability-blind")}
  if mode=="title"{title(with-notes:true);author-info()}
  else if mode=="cover"{title();if named{sect("Cover letter","cover-letter")}}
  else if mode=="repository"{title();sect("Supporting materials","supplement");sect("Supplementary captions","supplementary-caption")}
  else{
    if named{title(with-notes:true);author-info();if available("body") or available("abstract"){pagebreak(weak:true)}}
    title(blind-notes:true)
    abstract()
    oni-run-in-headings(s("body"),levels:(4,5))
    s("figures");s("tables")
    sect("Figure legends","figure-legends")
    if available("notes"){footnote(s("notes"))}
    data()
    appendix()
    if mode=="complete"{sect("Supporting materials","supplement");sect("Supplementary captions","supplementary-caption")}
    else if available("supplement") or available("supplementary-caption"){block(width:100%,text(style:"italic",[Supporting material is provided separately through an external repository.]))}
    refs()
    if mode=="complete" and named and available("cover-letter"){pagebreak(weak:true);sect("Cover letter","cover-letter")}
  }
}
