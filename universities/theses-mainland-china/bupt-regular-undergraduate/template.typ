#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif+zh-serif
  let sans=zh-sans+latin-serif
  let sheet=(paper:"a4",margin:(x:25mm,y:25mm))
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
  let new()=pagebreak(weak:true)
  let chapter(..xs)=if xs.pos().len()==1{[第#numbering("一",xs.pos().first())章]}else{numbering("1.1",..xs.pos())}
  let cen(c,n:16pt,f:sans,w:"bold")=align(center,{
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
    text([#c],font:f,size:n,weight:w)
  })
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let folio(fmt)=context cen(counter(page).display(fmt),n:9pt,f:latin-serif,w:"regular")
  let header=cen([北京邮电大学本科毕业设计(论文)],n:9pt,f:face,w:"regular")
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3.7pt,spacing:0pt,justify:true)
  leaf({
    v(36pt);cen([本 科 毕 业 设 计（论文）],n:26pt)
    v(1fr);cen([题目: #meta.title])
    v(1fr)
    let visible(k)=if blind{""}else{g(k)}
    let rows=(("姓　名",names.join("、")),("学　院",visible("school")),("专　业",g("major")),("班　级",visible("cohort")),
      ("学　号",visible("student_id")),("班内序号",visible("class_no")),("指导教师",visible("advisor")))
    align(center,grid(columns:(29mm,96mm),column-gutter:4pt,row-gutter:8pt,align:left+horizon,
      ..rows.map(((a,b))=>(text(a,font:face,size:16pt,weight:"bold"),
        block(width:100%,inset:(bottom:4pt),stroke:(bottom:.5pt),cen(b,n:16pt,f:face)))).flatten()))
    v(1fr);cen(g("date"),f:face);v(1fr)
  })
  if not blind{
    for k in ("assignment","assessment"){if k in slots{leaf(slots.at(k))}}
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else if "declaration" in slots {leaf(slots.declaration)}
    else{leaf({
      v(16pt);cen([北 京 邮 电 大 学]);v(20pt);cen([本科毕业设计（论文）诚信声明]);v(30pt)
      [本人声明所呈交的毕业设计（论文），题目《#meta.title》是本人在指导教师的指导下，独立进行研究工作所取得的成果。尽我所知，除了文中特别加以标注和致谢中所罗列的内容以外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得北京邮电大学或其他教育机构的学位或证书而使用过的材料。]
      par([申请学位论文与资料若有不实之处，本人承担一切相关责任。])
      v(28pt);[本人签名：　　　　　　日期：]
    })}
  }
  set par(first-line-indent:(amount:2em,all:true),leading:3.7pt,spacing:3.7pt,justify:true)
  if "abstract" in slots{leaf({
    cen(meta.title);v(12pt);cen([摘　要],n:15pt);v(12pt)
    slots.abstract
    if meta.keywords_list.len()>0{v(12pt);text([关键词],font:sans,weight:"bold");h(1em);meta.keywords_list.join("　")}
  })}
  if "abstract-en" in slots{leaf({
    set text(lang:"en",font:latin-serif)
    set par(first-line-indent:(amount:1em,all:true))
    cen(g("title_en"),f:latin-serif);v(12pt);cen([ABSTRACT],n:15pt,f:latin-serif);v(12pt)
    slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{v(12pt);strong([KEY WORDS]);h(.5em);meta.keywords_en_list.map(lower).join("  ")}
  })}
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:sans,weight:"bold",size:(16pt,14pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(inset:(left:if l>=3{2em}else{0pt}),above:8pt,below:8pt,sticky:true,it))
  }
  let body=nodes(slots.body)
  if body.any(root){
    page(..sheet,header:none,footer:folio("I"),footer-descent:6.83mm,numbering:none,{
      counter(page).update(1)
      cen([目　　录]);v(24pt)
      show outline.entry:it=>link(it.element.location(),block(inset:(bottom:4.3pt),{
        set par(leading:8pt,first-line-indent:0pt)
        let hd=it.element
        let marker=if hd.numbering==none{[]}else{
          text(numbering(hd.numbering,..counter(heading).at(hd.location())),font:if hd.level==1{zh-sans}else{face})
        }
        it.indented(marker,[#h(1em)#text(hd.body,font:face)#h(.3em)#box(width:1fr,it.fill)#h(.3em)#it.page()])
      }))
      outline(title:none,indent:2em,depth:3)
    })
  }
  set page(..sheet,header:header,footer:folio("1"),header-ascent:10mm,footer-descent:6.83mm,numbering:"1")
  counter(page).update(1);counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-kai,size:10.5pt)
  show figure.where(kind:image): it=>{
    show figure.caption: c=>{
      show regex("\\[[0-9]+([,，–-][0-9]+)*\\]$"): z=>super(z)
      c
    }
    it
  }
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(inset:(bottom:5pt),cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))（续）],n:10.5pt))
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.2pt),..h.children,
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:6pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    for x in items{
      if root(x){
        new();reset();n+=1
        if appendix{
          counter(heading).update(n - 1)
          let h=if x.body in ([],[ ]){heading([附录 #n],numbering:none)}else{heading(x.body,numbering:n=>[附录 #n],supplement:[附录])}
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f="1-1"
        set heading(numbering:if appendix{(..xs)=>numbering("1.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>if appendix{[附#numbering(f,i,k)]}else{numbering(f,i,k)})
        set math.equation(numbering:k=>[(#(if appendix{[附]})#numbering(f,i,k))])
        x
      }
    }
  }
  series(body)
  let tail(t,c)={new();heading(t,numbering:none,outlined:false);c}
  if slots.bibliography!=none and slots.bibliography!=[]{
    tail([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:0pt))
  }
  if not blind and "acknowledgements" in slots{tail([致　　谢],slots.acknowledgements)}
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let first=xs.position(root)
    if first==none{series((heading([]),)+xs,appendix:true)}
    else{
      let intro=xs.slice(0,first)
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      series((xs.at(first),)+intro+xs.slice(first+1),appendix:true)
    }
  }
  for (key,label) in (("foreign-source",[外文资料]),("translation",[外 文 译 文]),("proposal",[开题报告]),
    ("midterm",[中期进展情况检查表]),("supervisor-record",[教师指导毕业设计（论文）记录表])){
    if key in slots and not blind{leaf({cen(label);v(12pt);slots.at(key)})}
  }
}
