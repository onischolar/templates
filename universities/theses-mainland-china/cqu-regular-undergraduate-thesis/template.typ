#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

  show:oni-academic-defaults
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if b{""}else{g(k)}
  let ns=if b{()}else{meta.authors.map(a=>a.name)}
  let a=ns.join("、")
  let face=latin-serif+zh-serif
  let hei=latin-sans+zh-sans
  let geo=(paper:"a4",margin:(inside:35mm,outside:25mm,top:30mm,bottom:40mm))
  let next()=pagebreak(weak:true)
  let odd()={ [#metadata(none)<cqu-ug-before>];pagebreak(weak:true,to:"odd");[#metadata(none)<cqu-ug-after>] }
  let blank(p)=query(<cqu-ug-before>).zip(query(<cqu-ug-after>)).any(((a,b))=>a.location().page() < p and p < b.location().page())
  let clean(x)=page(..geo,header:none,footer:none,numbering:none,x)
  let items(x)=if x.func()==[].func(){x.children}else{(x,)}
  let chap(x)=x.func()==heading and x.depth==1
  let c(x,n:12pt,font:face,w:"regular")=block(width:100%,align(center,{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false);text(x,font:font,size:n,weight:w)
  }))
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  clean({
    v(22pt);c([重庆大学本科学生毕业论文（设计）],n:18pt,font:hei)
    v(46pt);c(meta.title,n:22pt,font:hei)
    v(43pt);align(center,image("emblem.png",width:35mm))
    v(55pt)
    let fields=if b{(([专　　业：],g("major")),)}else{(
      ([学　　生：],a),([学　　号：],p("student_id")),([指导教师：],p("supervisor")),([专　　业：],g("major")))}
    pad(left:126.4pt,text(font:hei,size:16pt,grid(columns:(80pt,1fr),align:left+top,row-gutter:11pt,..fields.map(((k,v))=>(box(k),v)).flatten())))
    if not b{
      v(36pt);c([重庆大学#p("college")],n:18pt,font:hei);v(13pt);c(p("date"),n:16pt,font:hei)
    }
  })
  clean({
    v(22pt);c([Undergraduate Thesis (Design) of Chongqing University],n:16pt,font:latin-serif,w:"bold")
    v(43pt);c(g("title_en"),n:22pt,font:latin-serif,w:"bold")
    v(45pt);align(center,image("emblem.png",width:35mm))
    if not b{
      v(34pt);c([By],n:16pt,font:latin-serif,w:"bold");v(7pt)
      c(if p("author_en")!=""{p("author_en")}else{a},n:16pt,w:"bold")
      v(22pt);c([Supervised by],n:16pt,font:latin-serif,w:"bold");v(7pt)
      c(if p("supervisor_en")!=""{p("supervisor_en")}else{p("supervisor")},n:16pt,w:"bold")
    }
    v(26pt);c(g("major_en"),n:18pt,font:latin-serif,w:"bold")
    if not b and p("college_en")!=""{v(7pt);c(p("college_en"),n:18pt,font:latin-serif,w:"bold")}
    v(7pt);c([Chongqing University],n:18pt,font:latin-serif,w:"bold")
    if not b{v(17pt);c(p("date_en"),n:16pt,font:latin-serif,w:"bold")}
  })
  let fol(f)=context if not blank(here().page()){c(counter(page).display(f),n:12pt,font:latin-serif)}
  let header=context if not blank(here().page()){
    let i=here().page()
    let q=counter(page).get().at(0,default:1)
    let h1=query(heading.where(level:1)).filter(x=>x.location().page()<=i).last(default:none)
    let s=if calc.even(q){[重庆大学本科学生毕业论文（设计）]}
      else if h1==none{[]}
      else if h1.numbering==none{h1.body}
      else{[#numbering(h1.numbering,..counter(heading).at(h1.location()))#h(1em)#h1.body]}
    c(s,n:9pt);v(2pt);line(length:100%,stroke:.4pt)
  }
  let n(..xs)=numbering("1.1",..xs.pos())
  set heading(numbering:n)
  show heading:hd=>{
    let i=calc.min(hd.level,4);let size=(16pt,15pt,14pt,12pt).at(i - 1)
    let x=if hd.numbering==none{hd.body}else{context [#counter(heading).display(hd.numbering)#h(.5em)#hd.body]}
    let font=if hd.body==[ABSTRACT]{latin-serif}else{hei}
    block(width:100%,above:if i<=2{20pt}else{0pt},below:if i==1{20pt}else{0pt},sticky:true,{
      set par(first-line-indent:0pt,leading:20pt - size,spacing:20pt - size,justify:false)
      align(if i==1{center}else{left},text(x,font:font,size:size,weight:"bold"))
    })
  }
  set page(..geo,header:header,header-ascent:10mm,footer:fol("I"),footer-descent:14mm,numbering:"I")
  counter(page).update(1)
  let abstract(doc,en:false)={
    heading(if en{[ABSTRACT]}else{[摘　要]},numbering:none)
    set text(font:if en{latin-serif}else{face},lang:if en{"en"}else{"zh"})
    doc
    let keys=if en{meta.keywords_en_list}else{meta.keywords_list}
    if keys.len()>0{block(above:20pt,[#text(if en{[Key words: ]}else{[关键词：]},font:if en{latin-serif}else{hei},weight:"bold")#keys.join(if en{"; "}else{"；"})])}
  }
  if "abstract" in slots{abstract(slots.abstract)}
  if "abstract-en" in slots{next();abstract(slots.at("abstract-en"),en:true)}
  let body=items(slots.body)
  if body.any(chap){
    next();heading([目　录],numbering:none,outlined:false)
    show outline.entry:e=>link(e.element.location(),{
      let i=calc.min(3,e.level)
      let size=if i==1{14pt}else{10.5pt}
      set text(font:if i<=2{hei}else{face},size:size)
      set par(first-line-indent:0pt,leading:20pt - size,spacing:20pt - size)
      e.indented(e.prefix(),[#e.body()#h(.35em)#box(width:1fr,repeat[.])#h(.35em)#e.page()])
    })
    outline(title:none,depth:3,indent:1em)
  }
  odd()
  set page(..geo,header:header,header-ascent:10mm,footer:fol("1"),footer-descent:14mm,numbering:"1")
  counter(page).update(1);counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  show figure.where(kind:image):set figure(supplement:[图],gap:7pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  show figure.where(kind:table):fg=>{
    let token=("cqu-table-start",fg.location())
    show figure.caption.where(position:top):cap=>block(width:100%,sticky:true,{metadata(token);cap})
    show table:it=>{
      let hd=it.children.at(0,default:none)
      if hd==none or hd.func()!=table.header or it.children.any(x=>x.func()==table.hline){it}
      else{
        let r=table.cell(colspan:hd.children.len(),inset:0pt,context {
          let anchor=query(metadata).find(x=>x.value==token)
          if anchor!=none and here().page()>anchor.location().page() and fg.numbering!=none{
            c([续表 #numbering(fg.numbering,..counter(figure.where(kind:table)).at(fg.location()))],n:10.5pt);v(4pt)
          }
        })
        table(columns:it.columns,inset:it.inset,align:it.align,table.header(r,table.hline(stroke:1pt),..hd.children,table.hline(stroke:.65pt)),
          ..it.children.slice(1),table.hline(stroke:1pt))
      }
    };fg
  }
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  let render(xs,i,ap:false)={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    counter(math.equation.where(block:true)).update(0)
    let nm(j)=numbering(if ap{"A.1"}else{"1.1"},i,j)
    show figure.where(kind:image):set figure(numbering:nm)
    show figure.where(kind:table):set figure(numbering:nm)
    set math.equation(numbering:j=>[(#nm(j))],number-align:right,supplement:[式])
    xs.join()
  }
  let starts(xs)=xs.enumerate().filter(((_,x))=>chap(x)).map(((i,_))=>i)
  let st=starts(body)
  if st.len()==0{render(body,1)}
  else{
    if st.first()>0{render(body.slice(0,st.first()),1)}
    for (i,k) in st.enumerate(){if i>0{odd()};render(body.slice(k,st.at(i+1,default:body.len())),i+1)}
  }
  let sec(t,x)={next();heading(t,numbering:none);x}
  if slots.bibliography not in (none,[]){sec([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:6.5pt,entry-spacing:6.5pt))}
  if "appendix" in slots{
    let xs=items(slots.appendix);let st=starts(xs)
    if st.len()==0{sec([附录 A],render(xs,1,ap:true))}
    else{for (i,j) in st.enumerate(){
      let sub(x)=if chap(x){labeled(heading([附录#numbering("A",i+1)：#x.body],numbering:none),target:x.at("label",default:none))}
        else if x.func()==heading{labeled(heading(x.body,level:x.depth,outlined:false,numbering:none),target:x.at("label",default:none))}else{x}
      let a=xs.slice(j,st.at(i+1,default:xs.len()))
      let prefix=if i==0 and j>0{xs.slice(0,j)}else{()}
      let anchor=prefix.last(default:none)
      let anchored=anchor!=none and anchor.func()==(context {}).func()
      let rest=if anchored{prefix.slice(0,-1)}else{prefix}
      let nodes=(if anchored{(anchor,)}else{()})+(a.first(),)+rest+a.slice(1)
      next();render(nodes.map(sub),i+1,ap:true)
    }}
  }
  if not b and "acknowledgements" in slots{sec([致　谢],slots.acknowledgements)}
  if not b{
    if p("declaration_pdf")!=""{next();oni-embed-pdf-pages(p("declaration_pdf"),pages:(1,))}
    else{clean({
      {show heading:x=>[];heading([原创性声明和使用授权书],numbering:none)}
      c([原创性声明],n:16pt,font:hei,w:"bold");v(18pt)
      [郑重声明：所呈交的论文（设计）《#meta.title》，是本人在导师的指导下，独立进行研究取得的成果。除论文（设计）中已经标注引用的内容外，本论文（设计）不包含其他人或集体已经发表或撰写过的作品成果。对本文的研究做出贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律后果，并承诺因本声明而产生的法律结果由本人承担。]
      v(17pt);align(left,[论文（设计）作者签名：　　　　　日期：　　　　　　])
      v(44pt);c([使用授权书],n:16pt,font:hei,w:"bold");v(18pt)
      [本论文（设计）作者完全了解学校有关保留、使用论文（设计）的规定，同意学校保留并向国家有关部门或机构送交论文（设计）复印件和电子版，允许论文（设计）被查阅和借阅。本人授权重庆大学将本论文（设计）的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制方式保存和汇编本论文（设计）。]
      v(16pt);[本论文（设计）属于：];parbreak();[保　密 □　　在　　　年解密后适用本授权书];parbreak();[不保密 □]
      v(21pt);align(left,[论文（设计）作者签名：　　　　　指导教师签名：　　　　　])
      v(11pt);align(left,[日期：　　　　　　　　　　　　日期：　　　　　　])
    })}
  }
}
