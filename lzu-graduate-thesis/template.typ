#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:30mm,bottom:25.4mm,x:31.7mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let anonymous=meta.is_blind
  let phd=meta.at("doctoral",default:false)
  let pro=meta.at("professional",default:false)
  let g(k)=meta.at(k,default:"")
  let p(k)=if anonymous{""}else{g(k)}
  let degree=if phd{"博士"}else{"硕士"}
  let names=if anonymous{()}else{meta.authors.map(x=>x.name)}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let chapter(..xs)=numbering("1.1",..xs.pos())
  let cen(c,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    text(c,size:n,font:font,weight:w)
  })
  let fmt(loc)={
    let start=query(<lzu-body>).at(0,default:none)
    if start!=none and loc.page()>=start.location().page(){"1"}else{"I"}
  }
  let display(loc)=numbering(fmt(loc),..counter(page).at(loc))
  let is-verso(loc)=calc.even(loc.page()) and (query(<lzu-before-recto>).any(
    x=>x.location().page()+1==loc.page()) or (
      not ("abstract" in slots or "abstract-en" in slots or "symbols" in slots)
      and not nodes(slots.body).any(root)
      and query(figure.where(kind:image)).len()==0
      and query(figure.where(kind:table)).len()==0
      and query(<lzu-body>).any(x=>x.location().page()==loc.page()+1)
    ))
  let header=context if not is-verso(here()){
    stack(dir:ttb,spacing:3pt,block(width:100%,text(font:face,size:9pt,grid(columns:(auto,1fr),
      "兰州大学"+degree+"学位论文",align(right,meta.title)))),line(length:100%,stroke:.5pt))
  }
  let folio=context if not is-verso(here()){cen(display(here()),n:9pt,font:latin-serif)}
  show: oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let school-color=if anonymous{white}else if phd{rgb("#f5dbdd")}else if pro{rgb("#f6f6f4")}else{rgb("#d8eaf8")}
  page(..sheet,fill:school-color,header:none,footer:none,numbering:none,{
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    text([学校代码：10730],size:10.5pt,font:zh-sans)
    grid(columns:(1fr,1fr),if g("class_code")!=""{text([分类号：#g("class_code")],size:10.5pt,font:zh-sans)},
      align(right,if g("secret")!=""{text([密级：#g("secret")],size:10.5pt,font:zh-sans)}))
    v(23mm);align(center,image("wordmark.png",width:67.5mm,height:16.1mm,fit:"stretch"))
    v(10mm);cen(degree+"学位论文",n:42pt,font:zh-serif,w:"bold")
    v(1fr)
    let rows=(("论文题目（中文）",meta.title),("",g("subtitle")),("论文题目（外文）",g("title_en")),
      ("作　者　姓　名",names.join("、")),(if pro{"类　型　领　域"}else{"学　科　专　业"},g("subject")),
      ("研　究　方　向",g("research")),("教　育　类　型",g("education")),("指　导　教　师",p("advisor")),
      ("合　作　导　师",p("coadvisor")),("论文工作时段",g("work_period")),("论文答辩日期",p("defense")))
      .filter(x=>x.last()!="")
    grid(columns:(45mm,1fr),column-gutter:6pt,row-gutter:9pt,
      ..rows.map(((k,v))=>(text(k,size:14pt),cen([#v],n:if k.starts-with("论文题目"){16pt}else{15pt},
        font:if k=="论文题目（外文）"{latin-serif}else{face},w:"bold"))).flatten())
    if p("submitted")!=""{v(6pt);cen(p("submitted"),n:15pt)}
    v(1fr);cen([校址：甘肃省兰州市城关区天水南路 222 号],n:10.5pt,font:zh-sans)
  })
  if not anonymous and meta.at("spine",default:false){
    leaf(align(center+horizon,block(width:20mm,height:223mm,{
      set text(font:zh-fangsong,size:14pt,top-edge:1em,bottom-edge:0pt)
      set par(leading:2pt,spacing:0pt,first-line-indent:0pt)
      let vert(t)=stack(dir:ttb,spacing:2pt,..str(t).clusters().map(x=>align(center,x)))
      vert(meta.title);v(1fr);vert(names.join("、"));v(1fr);vert("兰州大学");v(1fr);vert(g("cover_year"))
    })))
  }
  if not anonymous{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      cen([原 创 性 声 明],n:16pt,w:"bold")
      v(12pt)
      [本人郑重声明：本人所呈交的学位论文，是在导师的指导下独立进行研究所取得的成果。学位论文中凡引用他人已经发表或未发表的成果、数据、观点等，均已明确注明出处。除文中已经注明引用的内容外，不包含任何其他个人或集体已经发表或撰写过的科研成果。对本文的研究成果做出重要贡献的个人和集体，均已在文中以明确方式标明。]
      [本声明的法律责任由本人承担。]
      v(28pt);[论文作者签名：　　　　　　　　　日　期：]
      v(1fr);cen([关于学位论文使用授权的声明],n:16pt,w:"bold");v(12pt)
      [本人在导师指导下所完成的论文及相关的职务作品，知识产权归属兰州大学。本人完全了解兰州大学有关保存、使用学位论文的规定，同意学校保存或向国家有关部门或机构送交论文的纸质版和电子版，允许论文被查阅和借阅；本人授权兰州大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用任何复制手段保存和汇编本学位论文。本人离校后发表、使用学位论文或与该论文直接相关的学术论文或成果时，第一署名单位仍然为兰州大学。]
      v(24pt);[论文作者签名：　　　　　　　　　导师签名：]
    })}
  }
  if not anonymous and g("ai_pdf")!=""{oni-embed-pdf-pages(g("ai_pdf"),pages:(1,))}
  else if not anonymous or g("ai_review_text")!=""{leaf({
    cen([人工智能工具使用声明],n:16pt,font:zh-sans,w:"bold")
    v(20pt)
    if anonymous{g("ai_review_text")}else{g("ai_text")}
  })}
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:zh-sans,weight:"bold",size:(16pt,14pt,12pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    let title=if l==3{context {
      let n=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.5em)]}
      par(first-line-indent:(amount:2em,all:true),[#n#it.body])
    }}else{it}
    align(if l==1{center}else{left},block(above:(24pt,24pt,12pt,6pt).at(l - 1,default:6pt),below:(18pt,6pt,6pt,6pt).at(l - 1,default:6pt),sticky:true,title))
  }
  let recto()={
    [#metadata(none)<lzu-before-recto>]
    pagebreak(weak:true,to:"odd")
  }
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true,on-recto:false)={
    if on-recto{recto()}else{new()}
    heading(t,numbering:none,outlined:listed);c
  }
  let kw(tag,x,sep,font:zh-sans)=if x.len()>0{
    v(18pt)
    block({
      set par(first-line-indent:0pt)
      text(tag,size:14pt,font:font,weight:"bold")
      text(x.join(sep),size:12pt,font:font,weight:"bold")
    })
  }
  set page(..sheet,header:header,header-ascent:9mm,footer:folio,footer-descent:2.2mm,numbering:none)
  counter(page).update(1)
  [#metadata(none)<lzu-front>]
  if "abstract" in slots{
    new();v(24pt);cen(meta.title,n:16pt,font:zh-sans,w:"bold");v(18pt)
    heading([中文摘要],numbering:none);v(8pt);slots.abstract
    kw([关键词：],meta.keywords_list,"，",font:face)
  }
  if "abstract-en" in slots{
    new();v(24pt);cen(upper(str(g("title_en"))),n:16pt,font:latin-serif,w:"bold");v(18pt)
    show heading:set text(font:latin-sans)
    heading([Abstract],numbering:none);v(8pt)
    set text(font:latin-serif,lang:"en")
    slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,"; ",font:latin-serif)
  }
  let body=nodes(slots.body)
  if body.any(root){
    show outline.entry:it=>{
      let n=if it.level==1{14pt}else{12pt}
      set text(font:face,size:n)
      set par(leading:20pt - n,first-line-indent:0pt,spacing:0pt)
      pad(left:if it.level==1{0pt}else{24pt},link(it.element.location(),[
        #it.prefix()#if it.element.numbering!=none{h(1em)}#it.body()#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context display(it.element.location())
      ]))
    }
    title([目　录],outline(title:none,depth:3,indent:0pt),listed:false)
  }
  context {
    let pics=figure.where(kind:image)
    let tbls=figure.where(kind:table)
    if query(pics).len()>0{
      title([插图索引],outline(title:none,target:pics))
    }
    if query(tbls).len()>0{
      title([附表索引],outline(title:none,target:tbls))
    }
  }
  if "symbols" in slots{title([符号和缩略语说明],slots.symbols)}
  recto();counter(page).update(1);[#metadata(none)<lzu-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(2em))
  set footnote.entry(separator:line(length:25%,stroke:.5pt))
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
        let n=h.children.len()
        let continuation=table.cell(colspan:n,inset:0pt,context {
          if here().page()>f.location().page() and f.numbering!=none{
            let k=counter(figure.where(kind:table)).at(f.location())
            cen([表 #numbering(f.numbering,..k)（续）],n:10.5pt);v(5pt,weak:false)
          }
        })
        table(columns:(1fr,)*n,
          table.header(continuation,table.hline(stroke:1.5pt),..h.children,table.hline(stroke:.75pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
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
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,justify:true)
  set footnote(numbering:i=>context {
    let ns=query(footnote)
    let n=ns.at(i - 1,default:none)
    if n==none{"1"}else{str(ns.slice(0,i).filter(x=>x.location().page()==n.location().page()).len())}
  })
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    for x in items{
      if root(x){
        new();reset();n+=1
        if appendix{
          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A.1"}else{"1.1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[(#numbering(f,i,k))])
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    new()
    let xs=nodes(slots.appendix)
    let k=xs.position(root)
    if k==none{title([附　录],[]);reset();series(xs,appendix:true)}
    else{
      let prefix=xs.slice(0,k)
      let anchor=if prefix.len()>0 and repr(prefix.last().func())=="context"{(prefix.pop(),)}else{()}
      series(anchor+(xs.at(k),)+prefix+xs.slice(k+1),appendix:true)
    }
  }
  if "index" in slots{title([索　　引],slots.at("index"))}
  if not anonymous and ("biography" in slots or "publications" in slots){
    title([作者简历及攻读学位期间取得的学位论文创新性科研成果],{
      set text(size:10.5pt)
      set par(leading:5.5pt,spacing:5.5pt)
      slots.at("biography",default:[]);slots.at("publications",default:[])
    })
  }
  if not anonymous and "acknowledgements" in slots{
    title([致　　谢],{
      set text(font:zh-fangsong)
      set par(leading:4pt,spacing:4pt)
      slots.acknowledgements
    })
  }
  if not anonymous and g("back_pdf")!=""{oni-embed-pdf-pages(g("back_pdf"),pages:(1,))}
}
