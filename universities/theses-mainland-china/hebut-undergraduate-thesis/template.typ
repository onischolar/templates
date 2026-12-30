#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let design=g("design_report")==true
  let label-type=if design{"毕业设计说明书"}else{"毕业论文"}
  let short=if design{"设计"}else{"论文"}
  let appendix-first=meta.at("appendices_before_thanks",default:false)==true
  let face=(..latin-serif,..zh-serif)
  let base=(paper:"a4",margin:(x:27mm,top:34mm,bottom:25mm))
  let fmt(c,n:12pt,f:face,w:"regular")=text(c,font:f,size:n,weight:w)
  let center-row(c,n:18pt,f:zh-sans,w:"bold")=align(center,block({
    set par(first-line-indent:0pt,leading:3pt,justify:false)
    fmt(c,n:n,f:f,w:w)
  }))
  let blank-page()={
    [#metadata(none)<hebut-odd-before>]
    pagebreak(weak:true,to:"odd")
    [#metadata(none)<hebut-odd-after>]
  }
  let blank-back(physical)=calc.even(physical) and query(<hebut-odd-before>).zip(query(<hebut-odd-after>)).any(((a,b))=>
    a.location().page() < physical and physical < b.location().page())
  let next-page()=pagebreak(weak:true)
  let leaf(body)=page(..base,header:none,footer:none,numbering:none,{set par(spacing:0pt);body})
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let chapter(c)=c.func()==heading and c.depth==1
  let bs=nodes(slots.body)
  let hno(..nums)={
    let n=nums.pos()
    if n.len()==1{[第#numbering("一",n.first())章]}else{numbering("1.1",..n)}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(size:12pt,font:face,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:hno)
  show heading:hd=>{
    let d=hd.level
    let words=if hd.numbering==none{hd.body}else{context [#counter(heading).display(hd.numbering)#h(1em)#hd.body]}
    set par(first-line-indent:0pt,leading:3pt,justify:false)
    if d==1{block(width:100%,sticky:true,above:15pt,below:15pt,center-row(words))}
    else{block(sticky:true,above:if d==2{12pt}else{6pt},below:if d==2{12pt}else{6pt},
      fmt(words,n:(16pt,14pt,12pt).at(d - 2,default:12pt),f:if d==2{zh-sans}else{face},w:if d<=3{"bold"}else{"regular"}))}
  }
  let sec(t,target:none)=labeled(heading(t,numbering:none),target:target)
  let rule=stroke(.5pt)
  let field(c)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:rule),center-row(c,n:14pt,f:zh-kai,w:"regular"))
  let sig(c,w:23mm)=[#c #line(length:w,stroke:.4pt)]
  if p("cover_pdf")!=""{oni-embed-pdf-pages(p("cover_pdf"),pages:(1,))}
  else{leaf({
    align(center,image("cover-logo.png",width:52mm));v(12mm)
    center-row(label-type,n:42pt);v(15mm)
    grid(columns:(42mm,1fr),align:(left+horizon,center+horizon),row-gutter:4pt,
      fmt([题　　　目：],n:14pt,f:zh-kai), field(meta.title),
      ..if g("title_en")!=""{([],block(width:100%,inset:(bottom:2pt),stroke:(bottom:rule),center-row(g("title_en"),n:22pt,f:latin-serif)))}else{()},
      fmt([学　　　院：],n:14pt,f:zh-kai),field(g("college")),
      fmt([专　　　业：],n:14pt,f:zh-kai),field(g("major")),
      fmt([作　　　者：],n:14pt,f:zh-kai),field([#names.join("　")　#p("student_id")]),
      fmt([指 导 教 师：],n:14pt,f:zh-kai),field(p("advisor")),
      ..if p("outside_advisor")!=""{(fmt([校 外 导 师：],n:14pt,f:zh-kai),field(p("outside_advisor")))}else{()},
      fmt([评　阅　者：],n:14pt,f:zh-kai),field(p("reviewer")))
    if p("date")!=""{v(1fr);center-row(p("date"),n:12pt,f:zh-kai,w:"regular")}
  })}
  page(paper:"a4",margin:0pt,header:none,footer:none,numbering:none,[])
  if not blind{
    if p("statement_pdf")!=""{oni-embed-pdf-pages(p("statement_pdf"),pages:(1,))}
    else{leaf({
      v(12mm)
      center-row([原创性声明],n:16pt,f:zh-serif)
      v(12pt);set par(leading:8pt,spacing:8pt)
      [本人郑重声明：所呈交的#label-type，是本人在导师指导下，进行研究工作所取得的成果。除文中已经注明引用的内容外，本#short 不包含任何他人或集体已经发表的作品内容，也不包含本人为获得其他学位而使用过的材料。对本#short 所涉及的研究工作做出贡献的其他个人或集体，均已在文中以明确方式标明。本#label-type 原创性声明的法律责任由本人承担。]
      v(12mm);align(center,[#sig([作者签名：])　#sig([日期：],w:44mm)])
      v(15mm);center-row([关于#label-type 版权使用授权的说明],n:16pt,f:zh-serif)
      v(12pt)
      [本人完全了解河北工业大学关于收集、保存、使用#label-type 的以下规定：本科生在校攻读学位期间#(if design{"毕业设计"}else{label-type})工作的知识产权单位属河北工业大学，学校有权采用影印、缩印、扫描、数字化或其它手段保存#label-type；学校有权提供本#short 全文或者部分内容的阅览服务；学校有权将#label-type 的全部或部分内容编入有关数据库进行检索、交流；学校有权向国家有关部门或者机构送交#label-type 的复印件和电子版。]
      parbreak();[（保密的#label-type 在解密后适用本授权说明）]
      v(12mm);align(center,[#sig([作 者 签 名：])　#sig([日期：],w:44mm)])
      v(7mm);align(center,[#sig([导 师 签 名：])　#sig([日期：],w:44mm)])
    })}
    page(paper:"a4",margin:0pt,numbering:none,[])
  }
  let folio(k)=context{
    let physical=here().page()
    if not blank-back(physical){
      align(if calc.odd(physical){right}else{left},fmt(
        if k=="1"{[-#counter(page).display(k)-]}else{counter(page).display(k)},n:10.5pt,f:latin-serif))
    }
  }
  set page(..base,header:none,footer:folio("I"),footer-descent:3mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    v(12pt);center-row([摘　　要]);v(12pt)
    slots.abstract
    if meta.keywords_list.len()>0{v(15pt);block({set par(first-line-indent:0pt);[#strong([关键词])：#meta.keywords_list.join("；")]})}
    next-page()
  }
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    v(12pt);center-row([ABSTRACT],f:latin-serif);v(12pt)
    slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{v(15pt);block({set par(first-line-indent:0pt);[#strong([Key words]): #meta.keywords_en_list.join("; ")]})}
  }
  if bs.any(chapter){
    blank-page()
    v(12pt);center-row([目　　录]);v(12pt)
    show outline.entry:it=>{
      let f=if it.level==1{zh-sans}else{face}
      let loc=it.element.location()
      set text(font:f,size:12pt)
      link(loc,it.indented(if it.prefix()!=none{[#it.prefix()#h(.7em)]},[
        #it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)
        #context fmt(numbering("1",..counter(page).at(loc)),f:latin-serif)
      ]))
    }
    set par(leading:3pt,first-line-indent:0pt,justify:false)
    outline(title:none,depth:3,indent:2em)
  }
  blank-page()
  let running=if blind{none}else{block(width:100%,stroke:(bottom:.5pt),inset:(bottom:1pt),
    center-row([河北工业大学#if g("cohort")!=""{[#g("cohort")届]}#label-type],n:10.5pt,f:zh-serif,w:"regular"))}
  set page(..base,header:context {counter(footnote).update(0); if not blank-back(here().page()){running}},header-ascent:9mm,
    footer:folio("1"),footer-descent:3mm,numbering:none)
  counter(page).update(1)
  let enc(n)=if n<=20{str.from-unicode(9311+n)}else{str(n)}
  set footnote(numbering:enc)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(leading:0pt,first-line-indent:0pt,justify:true)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:2.6pt,justify:false)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2.6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  let fo(kind)=figure.where(kind:kind)
  let sequence(kind,pos)=query(fo(kind)).position(x=>x.location()==pos) + 1
  let read(k,n)=g(k).split("\n").at(n - 1,default:"")
  show figure.where(kind:image):fg=>context{
    let i=sequence(image,fg.location())
    let en=read("figures_en",i)
    align(center,block(width:96%,{
      fg
      if en!="" and fg.caption!=none and fg.numbering!=none{
        center-row([Figure #numbering(fg.numbering,..counter(fo(image)).at(fg.location()))#h(1em)#en],n:10.5pt,f:latin-serif,w:"regular")
      }
    }))
  }
  show figure.where(kind:table):fg=>context{
    let i=sequence(table,fg.location())
    let en=read("tables_en",i)
    let unit=read("table_units",i)
    let n=if fg.numbering!=none{numbering(fg.numbering,..counter(fo(table)).at(fg.location()))}else{[]}
    show figure.caption:c=>{
      c
      if en!=""{center-row([Table #n#h(1em)#en],n:10.5pt,f:latin-serif,w:"regular")}
      if unit!=""{align(right,fmt(unit,n:10.5pt))}
    }
    show table:it=>{
      let hdr=it.children.at(0,default:none)
      if hdr!=none and hdr.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let cols=hdr.children.len()
        let cont=table.cell(colspan:cols,inset:0pt,context if here().page()>fg.location().page() and fg.caption!=none{
          center-row([表 #n（续）#h(1em)#fg.caption.body],n:10.5pt,f:face,w:"regular")
          if unit!=""{align(right,fmt(unit,n:10.5pt))};v(5pt,weak:false)
        })
        table(columns:(1fr,)*cols,table.header(cont,table.hline(stroke:1.5pt),..hdr.children,table.hline(stroke:1pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    fg
  }
  let render(c,prefix,app:false)={
    for k in (image,table){counter(fo(k)).update(0)}
    counter(math.equation.where(block:true)).update(0)
    let n(i)=prefix+if app{str(i)}else{"."+str(i)}
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:i=>"("+n(i)+")",number-align:right)
    for x in c{x}
  }
  let marks(xs)=xs.enumerate().filter(((_,x))=>chapter(x)).map(((i,_))=>i)
  let ix=marks(bs)
  if ix.len()==0{render(bs,"1")}
  else{
    for x in bs.slice(0,ix.first()){x}
    for (a,k) in ix.enumerate(){
      if a>0{next-page()}
      render(bs.slice(k,ix.at(a + 1,default:bs.len())),str(a + 1))
    }
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    blank-page();sec([参考文献]);render-bib(slots.bibliography,size:10.5pt,leading:2.6pt,entry-spacing:2.6pt)
  }
  let appendices()=if "appendix" in slots{
    let xs=nodes(slots.appendix)
    let ax=marks(xs)
    if ax.len()==0{blank-page();sec([附录A]);render(xs,"A",app:true)}
    else{
      for (i,k) in ax.enumerate(){
        blank-page()
        let n=numbering("A",i + 1)
        let prefix=if i==0{xs.slice(0,k)}else{()};if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()};sec([附录#n#h(1em)#text(size:0pt)[ ]#xs.at(k).body],target:xs.at(k).at("label",default:none));render(prefix+xs.slice(k + 1,ax.at(i + 1,default:xs.len())),n,app:true)
      }
    }
  }
  if appendix-first{appendices()}
  if not blind and "publications" in slots{
    blank-page();sec([攻读学位期间所取得的相关科研成果]);slots.publications
  }
  if not blind and "acknowledgements" in slots{
    blank-page();sec([致　　谢])
    set text(font:(..latin-serif,..zh-fangsong))
    slots.acknowledgements
  }
  if not appendix-first{appendices()}
}
