#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:25mm,bottom:25mm,left:30mm,right:30mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0, -2) + zh-sans
  let phd=meta.at("doctoral",default:false)==true
  let prof=meta.at("professional",default:false)==true
  let deg=if phd{"博士学位论文"}else{"硕士学位论文"}
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let chapter(..xs)={
    let a=xs.pos()
    if a.len()==1{[第#h(.25em)#a.first()#h(.25em)章#h(2em)]}
    else if a.len()<=4{[#numbering("1.1",..a)#h(1em)]}
    else{[（#a.last()）#h(1em)]}
  }
  let root(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:4pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let back()=leaf(box(width:0pt,height:0pt))
  let blank(loc)=query(<pumc-end>).any(x=>x.location().page()==loc.page()-1) and query(<pumc-start>).any(x=>x.location().page()==loc.page()+1)
  let on-body(loc)={
    let start=query(<pumc-body>).at(0,default:none)
    start!=none and loc.page()>=start.location().page()
  }
  let fmt(loc)=if on-body(loc){"1"}else{"I"}
  let folio=context if not blank(here()){cen(counter(page).display(fmt(here())),n:9pt,font:latin-serif)}
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let rows(xs,bold:false)=align(center,block(width:75%,{
    set par(first-line-indent:0pt,leading:7pt,spacing:0pt,justify:false)
    set text(size:14pt,weight:if bold{"bold"}else{"regular"})
    grid(columns:(6.4em,1fr),row-gutter:8pt,column-gutter:5pt,align:left+top,..xs)
  }))
  let preprinted=g("preprinted_cover")==true
  let wrap=not anonymous and (phd or g("print_wrap")==true)
  let cover={
    set par(spacing:0pt)
    v(13mm)
    if not anonymous and not preprinted{
      align(center,grid(columns:(63mm,25mm,59mm),align:center+horizon,
        image("cn-school.png",width:63mm),image("emblem.png",width:25mm),image("cn-academy.png",width:59mm)))
    }else{v(25mm)}
    v(10mm)
    if preprinted{v(36pt)}else{cen(deg,n:36pt,font:zh-sans,w:"bold")}
    v(1fr);cen(meta.title,n:16pt,font:sans,w:"bold")
    v(1.5fr)
    rows(([作者姓名：],author,[指导教师：],p("advisor"),[学科专业：],g("major"),[完成时间：],g("date")),bold:true)
    v(1fr)
  }
  let stock=if preprinted{white}else if phd{rgb("#fcf2cb")}else{rgb("#e4efdf")}
  if wrap{
    page(width:420mm,height:297mm,margin:0pt,fill:stock,header:none,footer:none,numbering:none,{
      place(top+right,dx: -30mm,dy:25mm,block(width:150mm,height:247mm,cover))
      place(top+center,dy:30mm,block(width:12pt,height:237mm,{
        let flow(t)=stack(dir:ttb,spacing:0pt,..t.clusters().map(x=>box(height:12pt,text(x,font:zh-sans+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt))))
        flow("北京协和医学院"+deg);v(1fr);flow(author);v(1fr);flow(g("date"))
      }))
    })
  }else{page(..sheet,fill:stock,header:none,footer:none,numbering:none,cover)}
  back()
  leaf({
    set par(first-line-indent:0pt)
    if not anonymous{align(right,text([学校代码：10023],size:10.5pt))}
    if g("classification")!=""{align(right,text([密级：#g("classification")],size:10.5pt))}
    v(22mm);cen(deg,n:22pt,font:sans,w:"bold")
    if prof{v(4pt);cen([（专业学位）],n:15pt,font:sans)}
    v(1fr);cen(meta.title,n:15pt,font:sans)
    v(1.2fr)
    rows(([作者姓名：],author,[学　　号：],p("student_id"),[培养单位：],p("department"),
      [指导教师：],p("advisor"),..(if p("advisor_team")!=""{([导师小组：],p("advisor_team"))}else{()}),
      [学科专业：],g("major"),[研究方向：],g("research"),[完成日期：],g("date")))
    v(1fr)
  });back()
  if not anonymous{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      v(12mm);cen([独创性声明],n:16pt,font:sans,w:"bold");v(24pt)
      [本人声明所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。论文中除了特别加以标注和致谢的地方外，不包含其他人已经发表或撰写过的研究成果，也不包含为获得其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示谢意。]
      v(24pt);grid(columns:(1fr,1fr),[学位论文作者签名：],[签字日期：　　　年　月　日])
      v(40pt);cen([学位论文版权使用授权书],n:16pt,font:sans,w:"bold");v(24pt)
      [本学位论文作者完全了解北京协和医学院有关保存、使用学位论文的管理办法。北京协和医学院有权保留并向国家有关部门或机构送交论文，允许论文被查阅和借阅。本人授权北京协和医学院可以将学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文。]
      parbreak();[（保密的学位论文在解密后适用本授权书）]
      v(25pt);grid(columns:(1fr,1fr),row-gutter:20pt,[学位论文作者签名：],[导师签名：],[签字日期：　　　年　月　日],[签字日期：　　　年　月　日])
    })}
    back()
  }
  set heading(numbering:chapter,supplement:[章])
  show heading: it=>{
    let l=it.level
    set text(font:if l>=4{face}else{sans},weight:if l>=4{"regular"}else{"bold"},size:(16pt,15pt,14pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(inset:(left:if l>=4{2em}else{0pt}),above:if l<=2{24pt}else{12pt},below:if l==1{18pt}else{6pt},sticky:true,it))
  }
  let header=context if not blank(here()){
    let h=query(heading.where(level:1).before(here())).at(-1,default:none)
    let hd=query(heading.where(level:1)).filter(x=>x.location().page()==here().page()).at(0,default:h)
    if hd!=none{
      let hh=if hd.numbering==none{hd.body}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#hd.body]}
      move(dy:7.75mm,block(width:100%,cen(hh,n:9pt)))
    }
  }
  let recto()={
    [#metadata(none)<pumc-end>];pagebreak(weak:true,to:"odd");[#metadata(none)<pumc-start>]
  }
  let title(t,c,listed:true)={
    recto();heading(t,numbering:none,outlined:listed);c
  }
  let kw(tag,x,sep)=if x.len()>0{
    v(40pt)
    block({set par(first-line-indent:2em);text([#tag],font:sans,weight:"bold");x.join(sep)})
  }
  let body=nodes(slots.body)
  set page(..sheet,header:header,header-ascent:12mm,footer:folio,footer-descent:6.08mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots or "abstract-en" in slots or body.any(root){
    if "abstract" in slots{recto();cen(meta.title,n:16pt,font:sans,w:"bold");v(4pt);heading([摘要],numbering:none,outlined:false);slots.abstract;kw([关键词：],meta.keywords_list,"；")}
    if "abstract-en" in slots{
      show heading:set text(font:latin-serif)
      set text(font:latin-serif,lang:"en")
      recto();if g("title_en")!=""{cen(g("title_en"),n:16pt,font:latin-serif,w:"bold");v(4pt)};heading([ABSTRACT],numbering:none,outlined:false);slots.at("abstract-en");kw([KEYWORDS: ],meta.keywords_en_list.map(x=>upper(x.slice(0,1))+x.slice(1)),"; ")
    }
    if body.any(root){
      show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
        #text(it.body(),weight:if it.level==1{"bold"}else{"regular"})#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(fmt(it.element.location()),..counter(page).at(it.element.location()))
      ]))
      title([目录],outline(title:none,depth:3,indent:2em),listed:false)
      if g("catalogs")==true{
        title([插图清单],outline(title:none,target:figure.where(kind:image)),listed:false)
        title([附表清单],outline(title:none,target:figure.where(kind:table)),listed:false)
      }
      if "symbols" in slots{title([主要缩略词对照表],slots.symbols,listed:false)}
    }
  }
  recto()
  counter(page).update(1)
  [#metadata(none)<pumc-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-kai+latin-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:9.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(inset:(bottom:5pt),cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) #f.caption.body],n:10.5pt,font:zh-kai+latin-serif))
        })
        table(columns:(1fr,)*n,
          table.header(repeat,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  show super: it=>{
    show regex("\\[([0-9]+):([0-9]+(?:[-–][0-9]+)?)\\]"): c=>{
      let a=c.text.match(regex("\\[([0-9]+):([0-9]+(?:[-–][0-9]+)?)\\]")).captures
      [\[#a.at(0)\]#a.at(1)]
    }
    it
  }
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  set footnote(numbering:i=>context {
    let ns=query(footnote)
    let n=ns.at(i - 1,default:none)
    let j=if n==none{1}else{ns.slice(0,i).filter(x=>x.location().page()==n.location().page()).len()}
    if j<=20{("①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()).at(j - 1)}else{str(j)}
  })
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    for x in items{
      if root(x){
        if appendix{recto()}else{pagebreak(weak:true)};reset();n+=1
        if appendix{
          let h=heading([附录#if items.filter(root).len()>1{[ #n]}　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}

      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A1"}else{"1.1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering("1-1",i,k))
        show figure.where(kind:image):set figure(supplement:if appendix{[附图]}else{[图]})
        show figure.where(kind:table):set figure(supplement:if appendix{[附表]}else{[表]})
        set math.equation(numbering:k=>[（#numbering("1-1",i,k)）])
        x
      }
    }
  }

  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:0pt))
  }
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
  if "supplementary-references" in slots{title([附录　补充参考文献],slots.at("supplementary-references"))}
  if not anonymous and "acknowledgements" in slots{title([致谢],slots.acknowledgements)}
  if not anonymous and "publications" in slots{title([攻读学位期间取得的学术成果与奖励],slots.publications)}
}
