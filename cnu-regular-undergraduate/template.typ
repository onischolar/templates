#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:25mm,bottom:25mm,left:30mm,right:20mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let humanities=g("humanities")==true
  let chapter(..xs)={
    let ls=xs.pos();let n=ls.last()
    if not humanities{numbering("1.1",..ls)}
    else if ls.len()==1{[#numbering("一",n)、]}
    else if ls.len()==2{[（#numbering("一",n)）]}
    else if ls.len()==3{[#n. ]}
    else{[(#n)]}
  }
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let folio=context align(if calc.odd(here().page()){right}else{left},
    text([#"-" #counter(page).display("1") #"-"],font:face,size:10.5pt))
  let logo={align(center,image("header.png",width:41.3mm,height:9.8mm,fit:"stretch"));v(3pt);line(length:100%,stroke:.4pt)}
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:0pt,justify:true)
  let line-field(x)=block(width:100%,inset:(bottom:4pt),stroke:(bottom:.4pt),cen(x,n:16pt,w:"bold"))
  let subtitle=g("subtitle")
  leaf({
    align(right,text([论文编码：#g("class_code")],font:zh-kai,size:12pt))
    v(2em);cen([首都师范大学本科生毕业论文],n:26pt,w:"bold")
    v(1em);cen(meta.title,n:24pt,w:"bold")
    if subtitle!=""{v(8pt);cen([——#subtitle],n:18pt,w:"bold")}
    v(1fr)
    let rows=(("院（系）",p("department")),("专　业",p("major")),("年　级",p("year_group")),
      ("学　号",p("student_id")),("指导教师",p("advisor")),("论文作者",author),("完成日期",g("date")))
    align(center,grid(columns:(auto,73mm),column-gutter:12pt,row-gutter:11pt,
      ..rows.map(((k,v))=>(text(k,size:16pt,weight:"bold"),line-field(v))).flatten()))
    v(1fr)
  })
  if not anonymous{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      cen([首都师范大学本科生毕业论文（设计）原创性承诺书],n:18pt,w:"bold");v(15pt)
      table(columns:(auto,1fr,auto,1fr),inset:5pt,
        table.cell(colspan:1,[论文（设计）题目]),table.cell(colspan:3,meta.title),
        [学生姓名],[#author],[专业],[#p("major")],
        [学号],[#p("student_id")],[完成时间],[#p("duration")],
        [指导教师姓名],[#p("advisor")],[职称],[#p("advisor_title")])
      v(12pt);[承诺内容：]
      enum([本毕业论文（设计）是学生 #author 在导师 #p("advisor") 的指导下独立完成，凡涉及其他作者的观点和材料，均作了注释，如出现抄袭及侵犯他人知识产权的情况，愿按学校有关规定接受处理，并承担相应责任。],
        [学校有权保留并向上级有关部门送交本毕业论文（设计）的复印件和磁盘。])
      v(10pt);[备注：#p("statement_note")];v(1fr)
      align(right,[学生签名：　　　　　#linebreak()时　　间：　　　　　]);v(12pt)
      text([说明：学生毕业论文（设计）如有保密等要求，请在备注中明确，承诺内容第2条即以备注为准。],size:10.5pt)
    })}
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:zh-sans,weight:"bold",size:if humanities{12pt}else{(15pt,14pt,12pt,10.5pt).at(l - 1,default:10.5pt)})
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(above:if l==1{18.4pt}else{11.5pt},below:11.5pt,sticky:true,it))
  }
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  let kw(tag,x,sep,f)=if x.len()>0{
    block({set par(first-line-indent:2em,justify:false);text(tag,font:f,size:14pt);x.join(sep)})
  }
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  let body=nodes(slots.body)
  set page(..sheet,header:logo,header-ascent:19mm,footer:folio,footer-descent:7mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    cen([摘要],n:18pt,font:zh-sans,w:"bold");v(12pt)
    slots.abstract;kw([关键词：],meta.keywords_list,"；",zh-sans);new()
  }
  if "abstract-en" in slots{
    cen([Abstract],n:18pt,font:latin-serif,w:"bold");v(12pt)
    if g("title_en")!=""{cen(g("title_en"),n:18pt,font:latin-serif,w:"bold");v(10pt)}
    slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,"; ",latin-serif);new()
  }
  if body.any(root){
    cen([目　录],n:22pt,font:zh-sans,w:"bold");v(12pt)
    show outline.entry:it=>block(above:0pt,below:0pt,{
      set par(leading:3.5pt,spacing:3.5pt,first-line-indent:0pt)
      let size=if humanities{12pt}else{(15pt,14pt,12pt,10.5pt).at(it.level - 1,default:10.5pt)}
      link(it.element.location(),it.indented(it.prefix(),[
        #text(it.body(),weight:if it.level==1{"bold"}else{"regular"},size:size)#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context {
          let a=counter(page).at(it.element.location()).first()
          if humanities{[(#a)]}else{str(a)}
        }
      ]))
    })
    outline(title:none,depth:4,indent:1em);new()
  }
  if g("catalogs")==true{
    title([图目录],outline(title:none,target:figure.where(kind:image)),listed:false)
    title([表目录],outline(title:none,target:figure.where(kind:table)),listed:false);new()
  }
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        table(columns:(1fr,)*h.children.len(),
          table.header(table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right,numbering:n=>[（#n）])
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  set footnote.entry(separator:line(length:52.5mm,stroke:1pt))
  set footnote(numbering:i=>context {
    let ns=query(footnote)
    let n=ns.at(i - 1,default:none)
    let j=if n==none{1}else{ns.slice(0,i).filter(x=>x.location().page()==n.location().page()).len()}
    if j<=20{("①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()).at(j - 1)}else{str(j)}
  })
  let series(xs,app:false)={
    let i=0
    for x in xs{
      if root(x){
        if not humanities{new()}
        i+=1;counter(math.equation).update(0)
        if app{
          let h=heading([附录 #numbering("A",i)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
        }else{x}
      }else{
        let j=calc.max(i,1)
        set math.equation(numbering:k=>[（#numbering(if app{"A-1"}else{"1-1"},j,k)）])
        if app{set figure(numbering:k=>numbering("A-1",j,k));x}else{x}
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    new();heading(text([参考文献],font:zh-sans,size:18pt,weight:"bold"),numbering:none)
    render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:0pt)
  }
  if "appendix" in slots{
    new()
    let xs=nodes(slots.appendix)
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    if not xs.any(root){heading([附录],numbering:none)}
    series(xs,app:true)
  }
  if not anonymous and "acknowledgements" in slots{title([致谢],slots.acknowledgements)}
}
