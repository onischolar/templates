#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:[])
  let ser=zh-serif+latin-serif
  let sans=zh-sans+latin-sans
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(left:90pt,right:90pt,top:80pt,bottom:75pt),numbering:none,header:none,footer:none)
  set text(font:ser,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:3.8pt,spacing:3.8pt,first-line-indent:(amount:21pt,all:true))
  let secnum(..a)={
    let n=a.pos()
    if n.len()==1 {numbering("一、",n.first())}
    else if n.len()==3 {numbering("1.",n.last())}
    else if n.len()>=4 {numbering("（1）",n.last())}
    else {numbering("（一）",n.last())}
  }
  set heading(numbering:secnum)
  show heading:it=>{
    let prefix=context if it.numbering!=none {counter(heading).display(it.numbering)}
    block(sticky:true,width:100%,above:10.5pt,below:3.8pt,text(font:ser,size:10.5pt,weight:"bold")[#prefix#it.body])
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show figure.caption:set align(center)
  {
    set par(first-line-indent:0pt,leading:5.6pt,spacing:5.6pt)
    align(center,text(font:sans,size:16pt,weight:"bold",meta.title))
    if not blind {
      v(16pt)
      align(center,text(weight:"bold",([专业：#g("major")],[学生姓名：#names.join("、")],[#box("指导老师：")#g("advisor")]).join([　　 ])))
    }
  }
  if part("abstract")!=[] or meta.keywords_list.len()>0 {
    v(10.5pt)
    block(width:100%,above:0pt,below:0pt,{
      set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt,justify:true)
      if part("abstract")!=[] {strong("[摘要]");part("abstract")}
      if meta.keywords_list.len()>0 {parbreak();strong("[关键词]");meta.keywords_list.join("；")}
    })
  }
  if g("title_en")!="" or part("abstract-en")!=[] {
    v(10.5pt)
    block(width:100%,above:0pt,below:0pt,{
      set text(font:latin-serif+zh-serif,size:10pt,lang:"en")
      set par(first-line-indent:0pt,leading:3.7pt,spacing:3.7pt,justify:true)
      if g("title_en")!="" {
        align(center,text(size:16pt,weight:"bold",g("title_en")))
        v(10.5pt)
      }
      if part("abstract-en")!=[] {text(size:11pt,weight:"bold")[Abstract: ];part("abstract-en")}
      if meta.keywords_en_list.len()>0 {parbreak();text(size:11pt,weight:"bold")[Key Words: ];meta.keywords_en_list.join("; ")}
    })
  }
  if part("introduction")!=[] {let intro-content=part("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
    if intro-titled{for item in intro-nodes{
      if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
    }}else{heading([前言],numbering:none);intro-content}}
  slots.body
  if slots.bibliography not in (none,[]) {
    heading([参考文献],numbering:none)
    {set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt);(slots.at("bib_manual", default: none))};if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:3.8pt,entry-spacing:3.8pt)}
  }
}
