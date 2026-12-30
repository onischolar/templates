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
  let accepted=g("stage",d:"initial")=="accepted"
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
  show figure.where(kind:image):set figure.caption(position:bottom)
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
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else{c.at("children",default:()).map(plain).join("")+if c.has("body"){plain(c.body)}else{""}}
  let graphic-alt(c, panel-caption:"")={
    if c==none{return ()}
    if c.func()==image{
      let value=c.at("alt",default:none)
      return (if value==panel-caption{none}else{value},)
    }
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    let local-caption=panel-caption
    if c.func()==align and c.has("body"){
      let values=c.body.at("children",default:())
      if values.any(v=>v.func()==image){
        let blocks=values.filter(v=>v.func()==block)
        if blocks.len()>0{local-caption=plain(blocks.first().body).replace(regex("^\([a-z]\)\s*"),"")}
      }
    }
    children.map(x=>graphic-alt(x,panel-caption:local-caption)).flatten()
  }
  let alt-line(body,caption)={
    let values=graphic-alt(body)
    let cap=if caption==none{""}else{plain(caption)}
    let missing(x)=x==none or x=="" or x==cap
    let supplied=values.filter(x=>not missing(x)).dedup()
    if supplied.len()>0{block([\[#supplied.join("; ")\]])}
    if values.len()==0 or values.any(missing){block([\[Add a description of this image for accessibility.\]])}
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{p.words;p.captions;p.body;p.note;p.footnotes}
    else{p.body;p.captions;if accepted{alt-line(p.body,p.title)};p.note;p.footnotes}
  })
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
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let contact(a)={
    block(width:100%,{
      set par(justify:false,first-line-indent:0pt)
      strong(a.name);linebreak()
      if units(a).len()>0{units(a).join("; ");linebreak()}
      for (label,v) in (("Address",a.at("address",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Present address",a.at("present_address",default:""))){if has(v){[#label: #v];linebreak()}}
    })
  }
  let author-info()=if named and au.len()>0{
    let corresponding=au.filter(a=>a.at("corresponding",default:false))
    if corresponding.len()==0{
      let email-authors=au.filter(a=>has(a.at("email",default:"")))
      if email-authors.len()>0{corresponding=(email-authors.first(),)}
    }
    let others=au.filter(a=>a not in corresponding)
    heading(numbering:none,outlined:false)[Address for correspondence]
    for a in corresponding{contact(a)}
    if others.len()>0{heading(numbering:none,outlined:false)[Co-author information];for a in others{contact(a)}}
  }
  let disclosure(k,h,required:false)={
    let v=if named{g(k)}else{g("review_"+k)}
    if required or has(v){heading(numbering:none,outlined:false,h);if has(v){v;parbreak()}}
  }
  let coi()={
    let v=if named{g("competing_interests")}else{g("review_competing_interests")}
    if named and g("competing_interests_status")=="none" and not has(v){[The author(s) declare none.]}
    else if has(v){v}
  }
  let interests-declared()={
    let v=if named{g("competing_interests")}else{g("review_competing_interests")}
    let no=lower(v) in ("the author(s) declare none.","the author(s) declare none","none","none.","no competing interests.","no competing interests","the authors declare none.","the author declares none.")
    has(v) and g("competing_interests_status")!="none" and not no
  }
  let credit(required:false)=if named and (required or has(s("author-contributions"))){
    heading(numbering:none,outlined:false)[CRediT author contributions]
    if has(s("author-contributions")){s("author-contributions");parbreak()}
  }
  let cover()={
    title();identity()
    heading(numbering:none)[Cover letter]
    sec("cover-letter",[Scope and novelty])
    sec("highlights",[Highlights])
    sec("research-standards",[Research standards])
    sec("funding",[Funding])
    credit(required:true)
    disclosure("ai_disclosure",[Use of generative AI],required:true)
    heading(numbering:none,outlined:false)[Competing interests]
    coi()
  }
  if mode=="cover-letter"{if named{cover()};return}
  title()
  if mode=="supplement"{sec("supplement",[Supplementary material]);return}
  if not accepted{identity()}
  sec("abstract",[Abstract])
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  s("body");s("figures");s("tables")
  if accepted and named{sec("funding",[Funding])}
  disclosure("data_availability",[Data availability],required:true)
  disclosure("preregistration",[Preregistration])
  if accepted{credit(required:true)}
  disclosure("ai_disclosure",[Use of generative AI],required:true)
  if accepted or mode=="complete"{sec("acknowledgements",[Acknowledgements],allow:named)}
  else if named and has(s("acknowledgements")){block([Acknowledgements are added after acceptance.])}
  if accepted and interests-declared(){section([Competing interests],coi())}
  refs();appendix()
  if accepted{author-info()}
  if mode=="complete"{
    if named{pagebreak(weak:true);cover()}
    sec("supplement",[Supplementary material])
  }else if has(s("supplement")){block([Supplementary material is supplied separately.])}
}
