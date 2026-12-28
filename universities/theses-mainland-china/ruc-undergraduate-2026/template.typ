#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let blind=meta.is_blind
  let author=if blind{""}else{meta.authors.map(a=>a.name).join("、")}
  let margin=(left:20mm,right:15mm,top:20mm,bottom:20mm)
  let mid(c,n,font:zh-sans,weight:"regular")=align(center,text(c,size:n,font:font,weight:weight))
  let side(b)=page(paper:"a4",margin:margin,header:none,footer:none,b)
  set document(title:meta.title,author:if blind {()}else{meta.authors.map(a=>a.name)})
  set text(size:12pt,font:zh-serif,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  page(paper:"a4",margin:(x:20mm,y:20mm),header:none,footer:none,{
    set text(top-edge:.86em,bottom-edge:.19em)
    set par(first-line-indent:0pt,leading:6.5pt,justify:false)
    let coded=not blind and g("paper_code")!=""
    if coded {v(10.5pt);pad(right:26pt,align(right,text([论文编码：#g("paper_code")],font:zh-sans,size:12pt)))}
    v(if coded {24.1pt}else{47.9pt})
    mid([中国人民大学本科毕业论文（设计）],28pt,weight:"bold")
    v(1fr)
    mid(meta.title,28pt,weight:"bold")
    if g("subtitle")!="" {v(10pt);mid([——#g("subtitle")],20pt,weight:"bold")}
    if not blind {
      v(.95fr)
      let f=(("作　　者",author),("学　　院",g("school")),("专　　业",g("major")),
        ("年　　级",g("cohort")),("学　　号",g("student_id")),("指导教师",g("supervisor")),
        ("论文成绩",g("grade")),("完成日期",g("submitted"))).filter(x=>x.last()!="")
      if f.len()>0 {
        align(center,block(width:146mm,{
          set text(font:zh-sans,size:20pt)
          grid(columns:(37mm,1fr),row-gutter:7pt,column-gutter:2mm,
            ..f.map(((k,v))=>(align(right,box([#k：])),block(width:100%,above:0pt,below:0pt,inset:(bottom:1.4pt),stroke:(bottom:.6pt),v))).flatten())
        }))
      }
    }
    v(1.15fr)
  })
  if not blind and g("statement_pdf")!="" {
    set page(paper:"a4",margin:margin)
    oni-embed-pdf-pages(g("statement_pdf"),pages:range(1,calc.max(1,calc.floor(g("statement_pages",d:1)))+1))
  } else {
    side({
      set text(size:12pt,top-edge:.82em,bottom-edge:.18em)
      set par(leading:6pt,spacing:6pt)
      v(17pt);mid([中国人民大学学位论文原创性声明和使用授权说明],16pt,weight:"bold")
      v(19pt);mid([原创性声明],14pt,font:zh-serif,weight:"bold")
      v(14pt)
      [本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不含任何其他个人或集体已经发表或撰写过的作品或成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。]
      v(28pt);align(right,[论文作者签名：　　　　　　　　　]);parbreak()
      align(right,[日期：　　年　　月　　日　　　])
      v(38pt);mid([学位论文使用授权说明],14pt,font:zh-serif,weight:"bold")
      v(16pt)
      [本人完全了解中国人民大学关于收集、保存、使用学位论文的规定，即：]
      list([按照学校要求提交学位论文的印刷本和电子版本；],
        [学校可以公布论文的全部或部分内容，可以采用影印、缩印或其他复制手段保存论文。])
      v(26pt);align(right,[论文作者签名：　　　　　　　　　]);parbreak()
      align(right,[指导教师签名：　　　　　　　　　]);parbreak()
      align(right,[日期：　　年　　月　　日　　　])
    })
  }
  set page(paper:"a4",margin:margin,header:none,footer:none)
  set heading(numbering:"1.1")
  show heading: set text(font:zh-sans,size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading: set block(sticky:true,above:12pt,below:12pt)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:14pt)
  let section(c,b,listed:true)={
    pagebreak(weak:true)
    heading(c,numbering:none,outlined:listed);b
  }
  let keys(label,words,font:zh-sans)=if words.len()>0 {
    v(12pt);block({set par(first-line-indent:0pt);text(label,font:font,weight:"bold");h(.4em);words.join("　")})
  }
  if "abstract" in slots {section([摘要],{set par(leading:6pt,spacing:6pt);slots.abstract;keys([关键词：],meta.keywords_list)},listed:false)}
  if "abstract-en" in slots {
    set text(font:latin-serif,lang:"en")
    show heading:set text(font:latin-serif,weight:"bold")
    section([Abstract],{set par(leading:6pt,spacing:6pt);slots.at("abstract-en");keys([Key Words:],meta.keywords_en_list,font:latin-serif)},listed:false)
  }
  {
    show outline.entry: it => {
      link(it.element.location(),it.indented(it.prefix(),[
        #text(it.body(),size:10.5pt,font:if it.level==1 {zh-sans}else{zh-serif})
        #h(.35em)#box(width:1fr,it.fill)#h(.35em)#it.page()
      ]))
    }
    section([内容目录],outline(title:none,depth:2,indent:1.3em),listed:false)
  }
  pagebreak(weak:true)
  set page(numbering:"1",footer-descent:2.5mm,footer:context mid([第#counter(page).display("1")页],10.5pt,font:zh-serif))
  counter(page).update(1)
  counter(heading).update(0)
  show figure:set block(above:10pt,below:10pt)
  show figure.caption:set text(font:zh-serif,size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show table:set text(size:12pt,font:zh-serif)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set table(align:center+horizon,stroke:none)
  show figure.where(kind:table): fig => {
    show table: t => {
      let head=t.children.first()
      if head.func()==table.header and not t.children.any(x=>x.func()==table.hline) {
        table(columns:t.columns,align:t.align,table.header(table.hline(stroke:1.5pt),..head.children,table.hline(stroke:.75pt)),
          ..t.children.slice(1),table.hline(stroke:1.5pt))
      }else{t}
    }
    fig
  }
  set math.equation(numbering:"(1)",supplement:[式])
  let walk(doc,new-page:true)={
    let xs=if doc.func()==[].func(){doc.children}else{(doc,)}
    for entry in xs {
      if new-page and entry.func()==heading and entry.depth==1 and entry.at("outlined",default:true) {pagebreak(weak:true)}
      entry
    }
  }
  { set par(leading:7.5pt,spacing:7.5pt); walk(slots.body) }
  if not blind and g("print_body_signature",d:true)==true {
    v(22pt);align(left,text([作者签名：　　　　　　　　　],font:zh-sans,size:14pt))
  }
  if slots.bibliography!=none and slots.bibliography!=[] {
    section([参考文献],render-bib(slots.bibliography,size:12pt,leading:3pt,entry-spacing:4pt))
  }
  if "appendix" in slots {section([附录（附图）],{show heading:set heading(numbering:none,outlined:false);walk(slots.appendix,new-page:false)})}
  if not blind and "acknowledgements" in slots {section([致谢],slots.acknowledgements)}
}
