#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=meta.at(k,default:"")
  let base=(paper:"a4",margin:(x:31.8mm,y:25.4mm),header:none,footer:none,numbering:none)
  let face=(..latin-serif,..zh-sans)
  let cn=(..latin-serif,..zh-serif)
  let cover(c)=align(center,text(c,font:cn,size:22pt,weight:"bold"))
  let linefield(c)=block(width:180pt,stroke:(bottom:.65pt),inset:(bottom:3pt),align(center,text(c,font:cn,size:14pt)))
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  if not blind{
    page(..base,{
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      if g("semester")!=""{v(10mm);cover(g("semester"))}
      v(5mm);cover(meta.title);v(17mm)
      align(center,image("university.jpg",width:40%))
      v(1fr)
      align(center,grid(columns:(33mm,180pt),row-gutter:13pt,align:left+horizon,
        text([专业班级],font:cn,size:14pt),linefield(g("class_name")),
        text([姓　　名],font:cn,size:14pt),linefield(names.join("、")),
        text([学　　号],font:cn,size:14pt),linefield(g("student_id")),
        text([报告日期],font:cn,size:14pt),linefield(g("date"))))
      v(18mm)
    })
  }
  set page(..base)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:14.4pt,spacing:14.4pt)
  let hnum(..nn)={
    let n=nn.pos()
    if n.len()<=1{[]}
    else if n.len()==2{numbering("一、",n.last())}
    else{numbering("1.1",..n.slice(1))}
  }
  set heading(numbering:hnum)
  show heading:hd=>{
    let d=hd.level
    let c=if d==1 or hd.numbering==none{hd.body}else{context [#counter(heading).display(hd.numbering)#h(.45em)#hd.body]}
    let n=(16pt,14pt,12pt).at(d - 1,default:12pt)
    block(width:100%,sticky:true,above:if d==1{12pt}else{6pt},below:if d==1{20pt}else{5pt},{
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      align(if d==1{center}else{left},pad(left:if d>=3{24pt}else{0pt},text(c,font:face,size:n,weight:"bold")))
    })
  }
  show raw.where(block:true):it=>pad(left:30pt,it)
  show figure.caption:c=>{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    align(center,text(c.body,font:(..latin-serif,..zh-fangsong),size:9pt))
  }
  if blind{cover(meta.title)}
  if "abstract" in slots{heading([摘要],numbering:none);slots.abstract}
  if "abstract-en" in slots{heading([Abstract],numbering:none);slots.at("abstract-en")}
  slots.body
  if slots.bibliography not in (none,[]){heading([参考文献],numbering:none);render-bib(slots.bibliography)}
  if "appendix" in slots{heading([附录],numbering:none);slots.appendix}
  if not blind and "acknowledgements" in slots{heading([致谢],numbering:none);slots.acknowledgements}
}
