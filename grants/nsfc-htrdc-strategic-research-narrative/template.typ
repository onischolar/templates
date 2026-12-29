#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:[])
  let has(v)=v!=none and v!="" and v!=[] and v!=[ ]
  let blind=meta.at("is_blind",default:false)
  let team=if blind {()} else {meta.at("authors",default:())}
  let aspect(k)=if blind and k=="foundation" {[]} else {s(k)}
  let ff=zh-fangsong
  let heavy(t)=text(t,weight:"bold",stroke:.16pt)
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:84.6pt,right:72.8pt,top:72.3pt,bottom:84pt),
    foreground:context pdf.artifact(place(top+left,dx:108.1pt,dy:775.1pt,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1")))))
  set text(font:ff,size:14pt,lang:"zh",top-edge:14pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:0pt,leading:11.75pt,spacing:11.75pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let step=text.size+par.leading
    if it.placement==none {block(above:step,below:step,it)}
    else {set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let frame(c,h0,filled,x:0pt,width:100%,top:4.6pt)={
    pad(left:x,block(width:width,height:if filled {auto} else {h0},breakable:filled,
      above:0pt,below:0pt,inset:(x:5.5pt,top:top,bottom:8pt),stroke:.5pt,c))
  }
  let section(label,note,sticky:false,after:11.75pt)=block(width:100%,above:0pt,below:after,sticky:sticky,[#heavy(label)#note])
  let prose(c)=if has(c) {
    set par(first-line-indent: (amount: 2em, all: true))
    show heading: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    c
  } else { c }
  let write(v)=prose(v)
  let a=s("abstract")
  block(width:100%,height:45.3pt,above:0pt,below:0pt,stroke:.5pt,sticky:true,
    inset:(top:7.3pt),align(center,heavy[课题内容摘要（500 字内）]))
  frame({
    set text(size:10.5pt,top-edge:10.5pt)
    set par(leading:10pt,spacing:10pt)
    write(a)
  },343.8pt,has(a))
  pagebreak(weak:true)
  block(width:100%,height:43.7pt,above:0pt,below:0pt,stroke:.5pt,sticky:true,
    inset:(top:12pt),align(center,heavy[主要参与者基本情况]))
  let field(a,k)=str(a.at(k,default:""))
  let row(a)=(field(a,"name"),field(a,"age"),field(a,"position"),
    a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(x=>x!="").join("；"),field(a,"specialty"),[])
  let pads=range(calc.max(0,2 - team.len()))
  {
    set par(justify:false,leading:6pt,spacing:6pt)
    table(columns:(59.4pt,45pt,72pt,117pt,83.8pt,60.7pt),
      rows:(43.7pt,) + team.map(_=>auto) + pads.map(_=>35.7pt),stroke:.5pt,align:horizon+center,inset:(x:2pt,y:9pt),
      table.header([姓名],[年龄],[职称],[工作单位],[专业],[签名]),
      ..team.map(row).flatten(),..pads.map(_=>([],[],[],[],[],[])).flatten())
  }
  pagebreak(weak:true)
  let b=s("body")
  let refs=s("bibliography")
  frame({
    place(top+left,dx:-5.5pt,dy:47.7pt,line(length:426.1pt,stroke:.5pt))
    block(width:100%,height:52.3pt,above:0pt,below:0pt,sticky:true,align(center,heavy[课题基本情况]))
    section([一、相关研究文献简要评述],[（对已有相关研究观点和方法的评价与讨论，2000 字以内）],sticky:has(b) or has(refs))
    write(b)
    if has(refs) {set text(size:12pt);render-bib(refs)}
  },685.2pt,has(b) or has(refs),x:1.7pt,width:426.1pt)
  pagebreak(weak:true)
  let goals=s("objectives")
  frame({section([二、研究目标和内容],[（1500 字以内）],sticky:has(goals));write(goals)},653.9pt,has(goals),x:1.7pt,width:426.1pt)
  pagebreak(weak:true)
  let methods=s("methods")
  frame({
    set par(leading:17.2pt,spacing:17.2pt)
    section([三、研究方法与方案],[（包括研究思路、框架、进度安排等，2000 字以#linebreak()内）],sticky:has(methods),after:17.2pt)
    write(methods)
  },655.6pt,has(methods),width:426.1pt,top:7.3pt)
  pagebreak(weak:true)
  let base=aspect("foundation")
  let o=s("outcomes")
  frame({
    set par(leading:17.2pt,spacing:17.2pt)
    section([四、研究工作基础],[（1000 字以内）],sticky:has(base),after:17.2pt)
    if has(base) {block(width:100%,above:0pt,below:22pt,write(base))} else if not has(o) {v(483pt)}
    section([五、预期研究成果及创新点],[（500 字以内）],sticky:has(o),after:17.2pt)
    write(o)
  },676.7pt,has(base) or has(o),width:426.1pt,top:13.3pt)
}
