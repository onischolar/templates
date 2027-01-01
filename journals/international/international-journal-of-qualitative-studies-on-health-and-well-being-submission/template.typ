#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:0.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right, header-ascent:0.5in)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:0.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show ref:it=>if it.element!=none and it.element.func()==heading {link(it.target,it.element.body)}else{it}
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  show:oni-figures
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let decl(t,k)={
    let safe=k+"-blind"
    if named and available(k){sect(t,k)}
    else if available(safe){sect(t,safe)}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,x) in (("Present address",a.at("present_address",default:"")),("Department",a.at("department",default:"")),("Location",a.at("location",default:"")),("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Author note",a.at("note",default:""))){if has(x){block([#lab: #x])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Author note","author-note");sect("Contact details","contact-details");sect("Present address details","present-address")
    if mode=="title"{sect("Acknowledgments","acknowledgements");sect("Funding","funding");sect("Author contributions","author-contributions");sect("Disclosure of interest","conflicts");sect("Author biographies","biography")}
  }
  let count()=if has(g("word_count")){block([Word count: #g("word_count")])}
  let af()={
    let sections=(("abstract-purpose","Purpose"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusions","Conclusions"))
    if available("abstract") or sections.any(x=>available(x.first())){
      heading(numbering:none)[Abstract]
      {set par(first-line-indent:0pt);if available("abstract"){s("abstract")};for (k,label) in sections{if available(k){block([#strong(label+":") #s(k)])}}}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let references()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    let bits=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:bits.len())
      counter(heading).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,above:15.6pt,below:15.6pt,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        if cuts.len()==0{heading[Appendix]}
        bits.slice(start,stop).join()
      }
    }
  }
  let body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let value=if named{s("ethics")}else{s("ethics-blind")}
    let put()=if has(value){heading(level:2,numbering:none)[Ethics statement];value}
    let method=false;let done=false
    for e in nodes{
      if e.func()==heading and e.at("depth",default:0)==1{
        if method and not done{put();done=true}
        method=e.body in ([Methods],[Materials and Methods],[Methodology])
      }
      e
    }
    if not done{put()}
  }
  let supplementary()={sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption")}
  if mode=="title"{title();count();identity();if named{sect("Ethics statement","ethics")}}
  else if mode=="supplement"{title();supplementary();references()}
  else if mode=="graphical-abstract"{title();s("graphical-abstract")}
  else if mode=="cover"{title();if named{identity();sect("Cover letter","cover-letter")}}
  else{
    if named{title();count();identity();pagebreak(weak:true)}
    title();if not named{count()}
    af()
    body();sect("Tables","tables");sect("Figures","figures");sect("Figure captions","figure-legends")
    if named{sect("Acknowledgments","acknowledgements");sect("Author biographies","biography")}
    decl("Funding","funding")
    if available("body") or available("conflicts") or available("conflicts-blind"){
      heading(numbering:none)[Disclosure of interest]
      let conflict=if named{s("conflicts")}else{s("conflicts-blind")}
      if has(conflict){conflict}else if g("no_conflict",d:false){[The authors report there are no competing interests to declare.]}
    }
    decl("Author contributions","author-contributions")
    if available("body") or available("data-availability") or available("data-availability-blind"){
      heading(numbering:none)[Data availability statement]
      let data=if named{s("data-availability")}else{s("data-availability-blind")}
      if has(data){data}
    }
    if available("ai-declaration") or available("ai-declaration-blind"){
      heading(numbering:none)[Declaration of generative AI use]
      if named and available("ai-declaration"){s("ai-declaration")}else if available("ai-declaration-blind"){s("ai-declaration-blind")}
    }
    references();appendix()
    if mode=="complete"{supplementary();sect("Graphical abstract","graphical-abstract");if named{sect("Cover letter","cover-letter")}}
    else{
      if available("supplement") or available("supplementary-caption"){block([Supplementary materials are supplied separately.])}
      if available("graphical-abstract"){block([The graphical abstract is supplied separately.])}
      if named and available("cover-letter"){block([The cover letter accompanies the submission.])}
    }
  }
}
