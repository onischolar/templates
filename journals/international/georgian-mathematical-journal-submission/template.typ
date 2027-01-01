#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=meta.is_blind
  let authors=if blind{()}else{m("authors",default:())}
  let mode=m("document_part",default:"main")
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
  let affiliation(a)=if units(a).len()>0{units(a).join("; ")}else{a.at("affiliation",default:"")}
  let safe(k)=s(if blind{k+"-blind"}else{k})
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  // The journal links the generic De Gruyter big/online sample (210 × 280 mm).
  // Its one-column text area is 155 mm, with mirrored 18/37 mm margins.
  set page(width:210mm,height:280mm,margin:(inside:18mm,outside:37mm,top:23mm,bottom:24.3mm),numbering:"1",number-align:center+bottom,header:if has(m("running_title")) and mode in ("main","complete"){align(center,text(font:latin-sans,size:8pt,m("running_title")))}else{none})
  set text(font:latin-serif,size:9.5pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:3.5pt,spacing:3.5pt,first-line-indent:(amount:6mm,all:false),justify:true)
  set heading(numbering:"1.1")
  show heading:set text(font:latin-sans,size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:13pt,below:6.5pt,sticky:true)
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3):set text(size:9.5pt)
  show heading.where(level:4):set text(size:9.5pt,style:"italic")
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt)
  show table.cell:set par(first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let field(label,value)=if has(value){block(width:100%,[#strong(label) #value])}
  let sec(k,label)=if has(s(k)){heading(numbering:none,label);s(k)}
  let title-only()=if has(m("title")){block(width:100%,below:13pt,sticky:true,text(font:latin-sans,size:22pt,weight:"bold",m("title")))}
  let front()={
    if authors.len()>0{block(width:100%,below:7pt,sticky:true,text(font:latin-sans,size:12pt,authors.map(a=>a.name).join(", ")))}
    title-only()
    {
      set par(first-line-indent:0pt,justify:false)
      if has(s("abstract")){field("Abstract:",s("abstract"))}
      field("MSC 2010:",m("msc"))
      let keys=m("keywords_list",default:())
      if keys.len()>0{field("Keywords:",keys.join("; "))}
    }
  }
  let author-addresses()=if authors.len()>0{
    heading(numbering:none)[Author information]
    {
      set par(first-line-indent:0pt,justify:false)
      for a in authors{
        block(width:100%,sticky:true,strong(a.name))
        let details=(affiliation(a),a.at("address",default:""),a.at("email",default:""),if has(a.at("orcid",default:"")){[ORCID: #a.orcid]}).filter(has).dedup()
        if details.len()>0{block(width:100%,below:6.5pt,details.join([; ]))}
      }
    }
  }
  let capture(doc,only:false)={
    show: oni-figures
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((n:n,supplement:f.supplement,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<gmj-art>])
      if not only{block(width:100%,align(left,[Insert #f.supplement #if n!=none{n} here.]))}
    }
    if only{
      show figure.where(kind:table):none
      show table:none
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:none
      pdf.artifact(doc)
    }else{doc}
  }
  let replay(legends:false,art-only:false)=context for (i,p) in query(<gmj-art>).map(m=>m.value).enumerate(){
    if i>0 and not legends{pagebreak(weak:true)}
    let label=if p.n!=none{[#p.supplement #p.n. #if p.title!=none{p.title}]}else{p.title}
    if not legends{align(center,p.body)}
    if art-only{if p.n!=none{block(width:100%,[#p.supplement #p.n])}}
    else{
      if label!=none{block(width:100%,label)}
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let body-content()={
    s("body");s("figures");s("tables")
    if has(s("appendix")){
      counter(heading).update(0)
      {
        set heading(numbering:"A.1",supplement:[Appendix])
        show heading.where(level:1):h=>context block(width:100%,above:13pt,below:6.5pt,sticky:true,strong([Appendix #numbering(h.numbering,..counter(heading).at(h.location())) #h.body]))
        s("appendix")
      }
    }
  }
  let refs-list()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9.5pt,leading:3.5pt,entry-spacing:3.5pt)}
    else{s("bib_manual")}
  }
  if mode=="supplement"{title-only();sec("supplementary",[Supplementary material]);return}
  if mode in ("figures","captions"){
    capture(body-content(),only:true)
    if mode=="figures"{heading(numbering:none)[Figures];replay(art-only:true)}
    else{heading(numbering:none)[Figure legends];replay(legends:true);s("figure-legends")}
    return
  }
  front()
  capture(body-content())
  if not blind{sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding])}
  for (k,label) in (("author-contributions",[Author contributions]),("competing-interests",[Competing interests]),("data-availability",[Data availability]),("ai-declaration",[AI declaration])){
    if has(safe(k)){heading(numbering:none,label);safe(k)}
  }
  refs-list()
  context if query(<gmj-art>).len()>0 or has(s("figure-legends")){heading(numbering:none)[Figure legends];replay(legends:true);s("figure-legends")}
  if mode=="complete"{context if query(<gmj-art>).len()>0{pagebreak(weak:true);heading(numbering:none)[Figures];replay(art-only:true)}}
  sec("supplementary",[Supplementary material])
  author-addresses()
}
