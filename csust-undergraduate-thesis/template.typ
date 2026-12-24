#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let hide=meta.is_blind
  let ce=g("continuing")==true
  let p(k)=if hide{""}else{g(k)}
  let authors=if hide{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0,-2)+zh-sans
  let spec=(paper:if g("a3")==true{"a3"}else{"a4"},margin:(top:25mm,bottom:20mm,left:30mm,right:20mm))
  let flip()=pagebreak(weak:true)
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let root(x)=x.func()==heading and x.depth==1
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    text(c,size:n,font:f,weight:w)
  })
  let clean(c)=page(..spec,header:none,footer:none,numbering:none,c)
  let logo(w)=grid(columns:(w*.23,w*.77),image("crest.jpg",width:100%),image("wordmark.jpg",width:100%),align:horizon)
  let fields(rows,inset)=block(inset:(left:inset,right:inset),{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    grid(columns:(95pt,1fr),row-gutter:11pt,
      ..rows.map(((k,v))=>(text([#k：],size:16pt,weight:"bold"),
        block(width:100%,stroke:(bottom:.45pt),inset:(bottom:3pt),cen(v,n:16pt)))).flatten())
  })
  let students=authors.join("、")
  let common=(("学生姓名",students),(if ce{"学(考籍)号"}else{"学　　号"},p("student_code")),("班　　级",p("student_class")))
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:0pt,justify:true)
  clean({
    if not hide{
      v(if ce{23mm}else{15mm});align(center,logo(128mm));v(3mm)
      cen([CHANGSHA UNIVERSITY OF SCIENCE & TECHNOLOGY],n:14pt,f:latin-sans)
      v(1fr)
    }
    if ce{cen([继续教育学院],n:28pt,w:"bold");v(6mm)}
    cen(if ce{[毕业论文（设计）]}else{[毕业设计（论文）]},n:if ce{28pt}else{38pt},w:"bold")
    v(1fr)
    grid(columns:(52pt,1fr),column-gutter:8pt,text([题目：],size:18pt,weight:"bold"),
      block(width:100%,stroke:(bottom:.5pt),inset:(bottom:4pt),cen(meta.title,n:18pt,w:"bold")))
    if not hide{
      v(13mm)
      fields(common+(("专　　业",p("major")),("指导教师",p("advisor"))),17mm)
      v(12mm);cen(p("cover_date"),n:16pt,w:"bold")
    }
    v(.35fr)
  })
  if not hide{
    clean({
      v(24mm);cen(meta.title,n:22pt,f:sans,w:"bold")
      v(.63fr)
      let extra=if ce{()}else{(("所在学院",p("college")),)}
      fields(common+extra+(("指导教师",p("advisor")),(if ce{"完成时间"}else{"完成日期"},p("completion_date"))),23mm)
      v(.8fr)
    })
    if p("integrity_pdf")!=""{oni-embed-pdf-pages(p("integrity_pdf"),pages:(1,))}
    else if not ce{clean({
      v(8mm);cen([诚　信　声　明],n:15pt,f:sans,w:"bold")
      v(23mm)
      [本人声明：]
      par[1、本人所呈交的毕业设计（论文）是在老师指导下进行的研究（设计）工作及取得的研究（设计）成果；]
      par[2、据查证，除了文中特别加以标注和致谢的地方外，毕业设计（论文）中不包含其他人已经公开发表过的研究成果，也不包含为获得其他教育机构的学位而使用过材料；]
      par[3、我承诺，本人提交的毕业设计（论文）中的所有内容均真实、可信。]
      v(28mm);[作者签名：　　　　　　　　　　日期：　　　年　　月　　日]
    })}
  }
  let mark=context{
    set par(first-line-indent:0pt,justify:false,leading:2pt)
    grid(columns:if hide{(1fr,)}else{(52mm,1fr)},column-gutter:5mm,align:bottom,
      ..(if hide{()}else{(logo(52mm),)}),align(right,text(meta.title,font:sans,size:9pt)))
    v(2pt);line(length:100%,stroke:.5pt)
  }
  let section(x,content,listed:true)={flip();heading(x,numbering:none,outlined:listed);content}
  let chapter(..p)={
    let q=p.pos()
    if q.len()<=4{numbering("1.1",..q)}
    else{numbering(if q.len()==5{"A"}else{"a"},q.last())}
  }
  set heading(numbering:chapter)
  show heading:it=>{
    let l=it.level
    set text(font:sans,size:if it.numbering==none{16pt}else{(15pt,14pt,12pt,12pt).at(l - 1,default:12pt)},weight:"bold")
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(inset:(left:if l>=3{24pt}else{0pt}),above:if l==1{14pt}else{9pt},below:if l==1{14pt}else{9pt},sticky:true,it))
  }
  let kw(k,x,f)=if x.len()>0{
    v(14pt);block({set par(first-line-indent:0pt,spacing:0pt,justify:false)
      text([#k],size:14pt,font:f,weight:"bold");x.join(if f==latin-serif{"; "}else{"；"})})
  }
  set page(..spec,header:mark,header-ascent:6mm,footer:none,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  if "abstract" in slots{
    cen(meta.title,n:16pt,f:sans,w:"bold");v(12pt)
    cen([摘　要],n:15pt,f:sans,w:"bold");v(13pt)
    slots.abstract;kw("关键词：",meta.keywords_list,sans);flip()
  }
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    cen(upper(g("title_en")),n:16pt,f:latin-serif,w:"bold");v(12pt)
    cen([ABSTRACT],n:15pt,f:latin-serif,w:"bold");v(13pt)
    slots.at("abstract-en");kw("Key words: ",meta.keywords_en_list,latin-serif);flip()
  }
  let body=nodes(slots.body)
  if body.any(root){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),font:if it.level==1{sans}else{face},size:12pt,weight:if it.level==1{"bold"}else{"regular"})
      #h(.25em)#box(width:1fr,it.fill)#h(.25em)#context counter(page).at(it.element.location()).first()
    ]))
    cen([目　录],n:16pt,f:sans,w:"bold");v(15pt)
    outline(title:none,depth:3,indent:2em);flip()
  }
  set page(..spec,header:mark,header-ascent:6mm,footer:context cen(counter(page).display("1"),n:9pt),footer-descent:6mm,numbering:none)
  counter(page).update(1)
  counter(heading).update(0)
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>context{
    let token=("csust-table-start",f.location())
    show figure.caption.where(position:top):cap=>block(width:100%,sticky:true,{metadata(token);cap})
    show figure.caption:set text(weight:"bold")
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let r=table.cell(colspan:n,inset:0pt,context{let anchor=query(metadata).find(x=>x.value==token);if anchor!=none and here().page()>anchor.location().page() and f.numbering!=none{cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt,w:"bold");v(4pt)}})
        table(columns:(1fr,)*n,table.header(r,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let restart()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let spread(items,app:false)={
    let k=0
    let at=if app{items.position(root)}else{none}
    let prefix=if at!=none and at>0{items.slice(0,at)}else{()}
    let anchor=prefix.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func()
    if anchored{anchor}
    if app and not items.any(root){flip();restart();k=1;heading([附录 A],numbering:none)}
    for x in (if at!=none{items.slice(at)}else{items}){
      if root(x){
        flip();restart();k+=1
        if app{
          let h=heading([附录 #numbering("A",k)　#x.body],numbering:none)
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
          if k==1{for q in (if anchored{prefix.slice(0,-1)}else{prefix}){set figure(numbering:n=>numbering("A1",1,n));set math.equation(numbering:n=>[(#numbering("A1",1,n))]);q}}
        }else{x}
      }else{
        let j=calc.max(1,k)
        set figure(numbering:n=>numbering(if app{"A1"}else{"1.1"},j,n))
        show figure.where(kind:table):set figure(numbering:n=>numbering(if app{"A1"}else{"1-1"},j,n))
        set math.equation(numbering:n=>[(#numbering(if app{"A1"}else{"1-1"},j,n))])
        x
      }
    }
  }
  spread(body)
  if slots.bibliography!=none and slots.bibliography!=[]{section([参考文献],render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:0pt))}
  if not hide and "acknowledgements" in slots{section([致　谢],slots.acknowledgements)}
  if "appendix" in slots{spread(nodes(slots.appendix),app:true)}
  if p("attachments_pdf")!=""{
    let n=meta.at("attachments_pages",default:1)
    oni-embed-pdf-pages(p("attachments_pdf"),pages:range(1,calc.max(1,n)+1))
  }
}
