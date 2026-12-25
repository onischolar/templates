#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  let master=false
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let name=authors.join("、")
  let p(k)=if blind{""}else{g(k)}
  let face=zh-serif
  let black=latin-serif.slice(0,-2)+zh-sans
  let sheet=(paper:"a4",margin:if master{(x:31.7mm,y:25.4mm)}else{(left:28mm,right:25mm,top:30mm,bottom:29mm)})
  let leaf(data)=page(..sheet,header:none,footer:none,numbering:none,data)
  let print=g("duplex")==true
  let new()=pagebreak(weak:true,to:if print{"odd"}else{none})
  let cen(x,n:16pt,f:black,w:"bold")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    text(x,font:f,size:n,weight:w)
  }))
  let note(x)=block({set par(first-line-indent:0pt);x})
  let degree=if master{"学术学位硕士"}else{"学士"}
  let label=if master{"硕士学位论文"}else{"学士学位论文"}
  let display-title=if g("subtitle")==""{[ #meta.title ]}else{[#meta.title#linebreak()#g("subtitle")]}
  let row(l,t)=(
    text(l,size:14pt,weight:"bold"),
    align(center,block(width:100%,stroke:(bottom:.45pt),inset:(bottom:3pt))[#t]),
  )
  let rows(it,l:47mm)=grid(columns:(l,1fr),row-gutter:8pt,column-gutter:4pt,align:left+horizon,
    ..it.map(((a,b))=>row(a,b)).flatten())
  let pair(a,b,c,d)=grid(columns:(auto,1fr,auto,1fr),column-gutter:5pt,row-gutter:3pt,
    ..row(a,b),..row(c,d))
  let lower-fields=(([指导教师姓名及职称],p("advisor")),([学位授予单位和日期],p("awarded")))
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:0pt,justify:true)
  if not blind{
    leaf({
      set par(first-line-indent:0pt,leading:5pt,justify:false)
      pair([分类号],g("class_code"),[密级],g("secrecy"))
      v(4pt);pair([U D C],g("udc"),[编号],g("code"))
      v(19mm)
      cen([成都理工大学],n:if master{30pt}else{42pt},f:face)
      v(8mm);cen(if master{[硕　士　学　位　论　文]}else{[学　位　论　文]},n:22pt,f:face)
      v(1fr)
      rows((([题名和副题名],display-title),([作者姓名],name),lower-fields.first()))
      v(6pt);pair([申请学位级别],degree,[专业名称],g("major"))
      v(6pt);pair([论文提交日期],p("submitted"),[论文答辩日期],p("defended"))
      v(7pt);rows(((lower-fields.last()),))
      v(7pt);align(right,block(width:64%,rows((([答辩委员会主席],p("chair")),
        ..(if master{()}else{(([评阅人],p("reviewer")),)})),l:42mm)))
      v(.6fr);cen(p("date"),n:14pt,f:face)
    })
    if print{leaf([])}
    leaf({
      set par(first-line-indent:0pt,leading:5pt,justify:false)
      pair([分类号],g("class_code"),[学校代码],g("code"))
      v(4pt);pair([U D C],g("udc"),[密级],g("secrecy"))
      align(right,[学号 #p("student_id")])
      v(20mm);cen([成都理工大学#label],n:22pt,f:face)
      v(11mm);cen(display-title,n:22pt);v(8mm)
      cen(name,n:if master{16pt}else{18pt},f:if master{face}else{zh-kai},w:"regular")
      v(1fr)
      rows((lower-fields.first(),));v(7pt)
      pair([申请学位级别],degree,[专业名称],g("major"));v(7pt)
      pair([论文提交日期],p("submitted"),[论文答辩日期],p("defended"));v(7pt)
      rows((lower-fields.last(),));v(1fr)
      cen(p("date"),n:14pt,f:face,w:"regular")
    })
    if print{leaf([])}
    if p("statement_pdf")!=""{oni-embed-pdf-pages(p("statement_pdf"),pages:range(1,calc.max(1,calc.floor(g("statement_pages")))+1))}
    else{leaf({
      v(42pt)
      if master{
        cen([独创性声明],n:18pt);v(33pt)
        [本人声明所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。据我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得成都理工大学或其他教育机构的学位或证书而使用过的材料。与我一同工作的人员对本研究所做的任何贡献均已在论文中作了明确的说明并表示谢意。]
        v(18pt);note([学位论文作者签名：]);align(right,[　　年　　月　　日])
        v(1fr);cen([学位论文版权使用授权书],n:18pt);v(28pt)
        [本学位论文作者完全了解成都理工大学有关保留、使用学位论文的规定，有权保留并向国家有关部门或机构送交论文的复印件和磁盘，允许论文被查阅和借阅。本人授权成都理工大学可以将学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文。]
        [（保密的学位论文在解密后适用本授权书）]
        v(18pt);note([学位论文作者签名：]);v(6pt);note([学位论文作者导师签名：]);align(right,[　　年　　月　　日])
      }else{
        set text(size:14pt);set par(leading:9pt)
        cen([成都理工大学],n:18pt);v(10mm)
        cen([学士学位论文（设计）诚信承诺书],n:18pt);v(31pt)
        [本人郑重声明所呈交的学士学位论文（设计）是本人在指导教师指导下进行的研究工作及取得的研究成果。据我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得成都理工大学以外的其他教育机构的学位或证书而使用过的材料。与我一同工作的同学对本文研究所做的贡献均已在论文中作了明确的说明并表示谢意。]
        v(61pt);align(right,text([学生本人（签名）：　　　　　　　],font:black));v(7pt);align(right,text([　　年　　月　　日],font:black))
      }
      v(7mm)
    })}
    if print and (p("statement_pdf")=="" or calc.odd(calc.max(1,calc.floor(g("statement_pages"))))){leaf([])}
  }
  let kids(t)=if t.func()==[].func(){t.children}else{(t,)}
  let scheme(..ns)={
    let q=ns.pos()
    if q.len()==1{numbering("第一章",q.first())}else{numbering("1.1.1.1",..q)}
  }
  let body-marker()=query(<cdut-body>).at(0,default:none)
  let folio(loc)={
    let b=body-marker()
    if b!=none and loc.page()>=b.location().page(){numbering("1",..counter(page).at(loc))}
    else{numbering("I",..counter(page).at(loc))}
  }
  let section(loc)={
    let h=query(heading.where(level:1)).filter(x=>x.location().page() <= loc.page()).at(-1,default:none)
    if h==none{(1,[])}else if h.numbering==none{(1,h.body)}
    else{
      let i=counter(heading).at(h.location()).first()
      (i,[#numbering(scheme,i) #h.body])
    }
  }
  let edge=if master{[成都理工大学硕士学位论文]}else{
    let yr=g("cohort")
    if yr==""{[地球物理学院本科毕业生学士学位论文]}else{[地球物理学院 #yr 届本科毕业生学士学位论文]}
  }
  let running=context{
    let sec=section(here())
    let odd=calc.odd(here().page())
    let is-title=query(heading.where(level:1)).any(h=>h.location().page()==here().page())
    let item=if odd or not master and is-title{sec.last()}else{edge}
    if item!=[]{
      layout(size=>{
        let row=text(item,font:face,size:9pt)
        let rate=calc.min(1,size.width/measure(row,width:1500pt).width)
        align(center,scale(x:rate*100%,reflow:true,row))
      })
      line(length:100%,stroke:.5pt)
    }
  }
  set heading(numbering:scheme)
  show heading:it=>context{
    let l=it.level
    let size=(18pt,15pt,if master{14pt}else{12pt},12pt).at(l - 1,default:12pt)
    let special=it.numbering==none or it.body==[结论]
    let label=if special{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.7em)]}
    set par(first-line-indent:0pt,justify:false)
    if l==1{block(above:20pt,below:30pt,sticky:true,cen([#label#it.body],n:size))}
    else{block(above:7pt,below:4pt,sticky:true,align(left,text([#label#it.body],font:black,size:size,weight:"bold")))}
  }
  let title(t,listed:true,source:none)=preserve-heading(source,heading(t,numbering:none,outlined:listed))
  let toc=context{
    for e in query(heading).filter(x=>x.outlined and x.level <= 4){
      let pre=if e.numbering==none or e.body==[结论]{[]}else{[#numbering(e.numbering,..counter(heading).at(e.location()))#h(1em)]}
      block(above:3pt,link(e.location(),pad(left:(e.level - 1)*1.8em,[#pre#e.body #box(width:1fr,repeat[.]) #folio(e.location())])))
    }
  }
  let kw(l,values)=if values.len()>0{
    v(12pt);note([#strong(l)#values.join("；")])
  }
  set page(..sheet,header:running,header-ascent:if master{2.2mm}else{4mm},footer:context cen(folio(here()),n:9pt,f:latin-serif,w:"regular"),footer-descent:if master{7.2mm}else{11mm},numbering:none)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  counter(page).update(1)
  if "abstract" in slots{
    let h=title([摘要])
    if master{show heading:it=>cen(display-title,n:15pt);h}else{h}
    if master{v(16pt);cen([摘　要],n:16pt)}
    slots.abstract;kw([关键词：],meta.keywords_list);new()
  }
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    let h=title(if master{[Abstract]}else{[ABSTRACT]})
    if master and g("title_en")!=""{
      let t=if g("subtitle_en")==""{g("title_en")}else{[#g("title_en")#linebreak()#g("subtitle_en")]}
      show heading:it=>cen(t,n:15pt,f:latin-serif);h
    }else{h}
    if master and g("title_en")!=""{v(16pt);cen([Abstract],n:16pt,f:latin-serif)}
    slots.at("abstract-en");kw(if master{[Keywords: ]}else{[Key words: ]},meta.keywords_en_list);new()
  }
  if "abstract" in slots or "abstract-en" in slots or kids(slots.body).any(x=>x.func()==heading){
    title([目　录],listed:false)
    {set par(first-line-indent:0pt);toc};new()
  }
  counter(page).update(1);[#metadata(none)<cdut-body>];counter(heading).update(0)
  let id(sel,n)=context{
    let all=query(sel)
    let target=all.at(n - 1,default:none)
    let bucket(loc)={
      let a=query(<cdut-app>).filter(x=>x.location().page() <= loc.page()).len()
      if a>0{numbering("A",a)}else{section(loc).first()}
    }
    if target==none{[1-#n]}else{
      let k=bucket(target.location())
      let j=all.slice(0,calc.min(n,all.len())).filter(x=>bucket(x.location())==k).len()
      [#(k)-#j]
    }
  }
  show heading.where(level:1):it=>{if it.numbering!=none{new()};it}
  show figure.where(kind:image):set figure(supplement:[图],numbering:n=>id(figure.where(kind:image),n))
  show figure.where(kind:table):set figure(supplement:[表],numbering:n=>id(figure.where(kind:table),n))
  set math.equation(numbering:n=>[（#id(math.equation.where(block:true),n)）],supplement:[式],number-align:right)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:black,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  set table(stroke:none,inset:(x:3pt,y:3pt),align:center+horizon)
  show figure.where(kind:table):f=>{
    show table:t=>{
      let r=t.children.at(0,default:none)
      if r!=none and r.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let sel=figure.where(kind:table)
        let repeat=table.cell(colspan:r.children.len(),inset:0pt,context if here().page() > f.location().page() and f.caption!=none{
          block(width:100%,inset:(bottom:5pt),cen([表 #id(sel,counter(sel).at(f.location()).first()) #f.caption.body（续）],n:10.5pt))
        })
        table(columns:t.columns,table.header(repeat,table.hline(stroke:1pt),..r.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    }
    f
  }
  show footnote.entry:set text(font:face,size:9pt)
  slots.body
  if not blind and "acknowledgements" in slots{new();title([致谢],listed:not master);slots.acknowledgements}
  if slots.bibliography!=none{new();title([参考文献]);render-bib(slots.bibliography,size:12pt,leading:7pt)}
  if master and not blind and "publications" in slots{new();title([攻读学位期间取得学术成果]);slots.publications}
  if "appendix" in slots{
    let a=kids(slots.appendix)
    let headings=a.any(x=>x.func()==heading and x.depth==1)
    let idx=0
    if not headings{new();[#metadata(none)<cdut-app>];title([附录 A]);counter(heading).update((1,))}
    for x in a{
      if x.func()==heading and x.depth==1{idx+=1;new();[#metadata(none)<cdut-app>];title([附录 #numbering("A",idx) #x.body],source:x);counter(heading).update((idx,))}
      else{set heading(numbering:"A.1");x}
    }
  }
}
