#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=meta.at(k,default:"")
  let use(k)=meta.at(k,default:true)!=false
  let face=(..latin-serif,..zh-serif)
  let base=(paper:"a4",margin:(x:22mm,y:25mm))
  let textc(c,n:18pt,f:face,w:"bold")=text(c,font:f,size:n,weight:w)
  let center-title(c,n:18pt)=align(center,textc(c,n:n))
  let under(c)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.6pt),align(center,textc(c,n:16pt,w:"regular")))
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let has-head=nodes(slots.body).any(c=>c.func()==heading)
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.8pt,spacing:7.8pt,justify:true)
  if not blind and use("show_cover"){
    page(..base,header:none,footer:none,numbering:none,{
      set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
      v(5mm);align(center,image("cover-seal.svg",width:70mm));v(10mm)
      center-title([#underline(meta.title) 课程设计报告],n:22pt)
      v(25mm)
      align(center,grid(columns:(39mm,75mm),column-gutter:7pt,row-gutter:11pt,align:left+horizon,
        ..(([学　　院：],g("department")),([专　　业：],g("major")),([班　　级：],g("class_name")),([姓　　名：],names.join("、")),([学　　号：],g("student_id")),([指导教师：],g("supervisor"))).map(((k,v))=>(textc(k),under(v))).flatten()))
      v(19mm);align(center,textc(g("date"),n:16pt,w:"regular"))
    })
  }
  let abs(k,t,keys,s)=if k in slots and use("show_abstract"){
    page(..base,header:none,footer:none,numbering:none,{
      center-title(t);v(18pt);slots.at(k)
      if keys.len()>0{v(24pt);block({set par(first-line-indent:0pt);[#strong(s)#keys.join("；")]})}
    })
  }
  abs("abstract",[摘　要],meta.keywords_list,[关键词：])
  abs("abstract-en",[Abstract],meta.keywords_en_list,[Keywords: ])
  let head=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.4pt),{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    grid(columns:(32mm,1fr),column-gutter:4mm,align:left+horizon,
      if blind{[]}else{image("running-seal.svg",height:8mm)},align(right,textc(meta.title,n:10.5pt)))
  })
  set page(..base,header:head,header-ascent:10mm,numbering:none,
    footer:context align(center,textc(if blind{[第 #counter(page).display("1") 页]}else{[合肥工业大学 - 第 #counter(page).display("1") 页]},n:10pt,w:"regular")))
  counter(page).update(1)
  if has-head and use("show_contents"){
    center-title([目　录]);v(18pt)
    outline(title:none,depth:3,indent:2em)
    pagebreak(weak:true)
  }
  set heading(numbering:"1.1.1")
  show heading:hd=>{
    let d=hd.level
    let n=(18pt,15pt,13pt).at(d - 1,default:12pt)
    let c=if hd.numbering==none{hd.body}else{context [#counter(heading).display(hd.numbering)#h(.4em)#hd.body]}
    block(width:100%,above:1.4em,below:1em,sticky:true,{
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      align(if d==1{center}else{left},textc(c,n:n,f:if d==1{zh-sans}else{face}))
    })
  }
  show footnote:set text(fill:blue)
  set footnote(numbering:"[1]")
  show raw.where(block:true):block.with(fill:luma(246),inset:10pt,radius:4pt,width:100%,stroke:.5pt+luma(200))
  show raw.where(block:false):box.with(fill:luma(240),inset:(x:3pt,y:0pt),outset:(y:3pt),radius:2pt)
  show figure.caption:set text(font:zh-sans,size:10pt)
  show figure.caption:set par(first-line-indent:0pt)
  show table:set text(font:face,size:10pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let section-index=counter(heading)
  let cap(i)=context numbering("1.1",section-index.get().at(0,default:0),i)
  show figure.where(kind:image):set figure(supplement:[图],numbering:cap)
  show figure.where(kind:table):set figure(supplement:[表],numbering:cap)
  show figure.where(kind:table):set figure.caption(position:top)
  show math.equation.where(block:true):set math.equation(numbering:i=>context numbering("(1.1)",section-index.get().at(0,default:0),i))
  let major(c)=c.func()==heading and c.depth==1
  let xs=nodes(slots.body)
  for c in xs{
    if major(c){
      for k in (image,table){counter(figure.where(kind:k)).update(0)}
      counter(math.equation.where(block:true)).update(0)
    }
    c
  }
  if use("show_references") and slots.bibliography not in (none,[]){heading([参考文献],numbering:none);render-bib(slots.bibliography)}
  if use("show_appendix") and "appendix" in slots{heading([附录],numbering:none);slots.appendix}
  if not blind and "acknowledgements" in slots{heading([致谢],numbering:none);slots.acknowledgements}
}
