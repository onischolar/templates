#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:0.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"manuscript")
  let lead=15.6pt
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0.5in,leading:lead,spacing:lead,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:14pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set text(weight:"regular",style:"italic")
  show quote.where(block:true):set block(above:13.8pt,below:13.8pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>block(width:100%,sticky:true,{
    set par(justify:false,first-line-indent:0pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  })
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)")
  show:oni-figures
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let ap=s("appendix");let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0);counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:14pt,below:6pt,sticky:true,strong([Appendix #letter. #h.body]))
        set figure(numbering:n=>numbering("A.1",i+1,n));set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
      }
    }
  }
  let section(h,v)=if has(v){heading(numbering:none,outlined:false,h);v;parbreak()}
  let sec(k,h,allow:true)=if allow{section(h,s(k))}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,{set par(justify:false);align(center,strong(meta.title))})}
  let identity()=if named{
    set par(justify:false)
    for a in au{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      align(center,[#a.name#if units.len()>0{[; #units.join("; ")]}])
      for (label,v) in (("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Present address",a.at("present_address",default:""))){if has(v){align(center,[#label: #v])}}
    }
  }
  let disclosure(k,h,required:false)={
    let v=if named{g(k)}else{g("review_"+k)}
    if required or has(v){heading(numbering:none,outlined:false,h);if has(v){v;parbreak()}}
  }
  let cover()={
    title();identity()
    heading(numbering:none)[Cover letter]
    sec("cover-letter",[Scope and novelty])
    sec("highlights",[Highlights])
    sec("research-standards",[Research standards])
    disclosure("data_availability",[Data and code availability],required:true)
    disclosure("competing_interests",[Competing interests],required:true)
    disclosure("ai_disclosure",[Generative AI disclosure])
  }
  if mode=="cover-letter"{if named{cover()};return}
  title()
  if mode=="supplement"{sec("supplement",[Supplementary material]);return}
  identity()
  sec("abstract",[Abstract])
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  s("body");s("figures");s("tables")
  disclosure("competing_interests",[Competing interests],required:true)
  disclosure("preregistration",[Pre-registration])
  disclosure("data_availability",[Data and code availability],required:true)
  disclosure("ai_disclosure",[Generative AI disclosure])
  if g("stage",d:"initial")=="accepted" or mode=="complete"{sec("acknowledgements",[Acknowledgements],allow:named)}
  else if named and has(s("acknowledgements")){block([Acknowledgements are added after acceptance.])}
  refs();appendix()
  if mode=="complete"{
    if named{pagebreak(weak:true);cover()}
    sec("supplement",[Supplementary material])
  }else if has(s("supplement")){block([Supplementary material is supplied separately.])}
}
