#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:30mm,bottom:25mm,left:25mm,right:25mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let chapter(..xs)=if xs.pos().len()==1{[第#xs.pos().first()章#h(1em)]}else{[#numbering("1.1",..xs.pos())#h(1em)]}
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c,head:none)=page(..sheet,header:head,header-ascent:15mm,footer:none,numbering:none,c)
  let card-fields(rows)={
    let cells=rows.filter(x=>x.last()!="" and x.last()!=none)
    if cells.len()>0{
      set text(size:14.35pt)
      set par(first-line-indent:0pt,spacing:0pt,leading:4pt,justify:false)
      align(center,block(width:74%,grid(columns:(6em,1fr),column-gutter:5pt,row-gutter:13.85pt,
        ..cells.map(((k,v))=>(text(k,weight:"bold",font:zh-sans),v)).flatten())))
    }
  }
  let track=[北京交通大学毕业设计（论文）]
  let running(head-right)=move(dy:5.6mm,stack(dir:ttb,spacing:1pt,
    block(width:100%,text(font:latin-serif+zh-serif,size:14pt,grid(columns:(auto,1fr),
      track,align(right,head-right)))),line(length:100%,stroke:2.5pt),line(length:100%,stroke:1pt)))
  let on-body(loc)={
    let start=query(<bjtu-body>).at(0,default:none)
    start!=none and loc.page()>=start.location().page()
  }
  let fmt(loc)=if on-body(loc){"1"}else{"I"}
  let folio=context cen(counter(page).display(fmt(here())),n:10.5pt)
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:0pt,justify:true)
  leaf({
    if not anonymous{v(6mm);align(center,image("logo.png",width:107mm))}
    else{v(35mm)}
    v(11mm);cen([本科毕业论文（设计）],n:22pt,w:"bold")
    v(1fr)
    let cover-title(t,f)=context {
      let natural=measure(text([#t],font:f,size:18pt,weight:"bold")).width
      cen(t,n:if natural<=160mm{18pt}else{24pt},font:f,w:"bold")
    }
    cover-title(meta.title,zh-sans)
    if g("title_en")!=""{v(15pt);cover-title(g("title_en"),latin-serif)}
    v(1fr)
    align(center,grid(columns:(6em,76mm),row-gutter:8pt,column-gutter:8pt,align:left+horizon,
      ..(("学院：",p("department")),("专业：",p("major")),("学生姓名：",author),("学号：",p("student_id")),
        ("指导教师：",p("advisor"))).map(((k,v))=>(text(k,size:16pt),
          block(width:100%,inset:(bottom:3pt),stroke:(bottom:.5pt),cen(v,n:14pt)))).flatten()))
    v(12mm)
    if not anonymous{cen([北京交通大学],n:15pt,w:"bold")}
    cen(g("date"),n:15pt)
  })
  if not anonymous{
    if g("integrity_pdf")!=""{oni-embed-pdf-pages(g("integrity_pdf"),pages:(1,))}
    else{leaf({
      cen([学士论文诚信声明],n:18pt,font:zh-sans,w:"bold")
      v(14pt)
      [本人声明所呈交的毕业论文（设计），题目#underline(meta.title)是本人在指导教师的指导下，独立进行研究工作所取得的成果。尽我所知，除了文中特别加以标注和谢中所罗列的内容以外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得北京交通大学或其他教育机构的学位或证书而使用过的材料。]
      parbreak();[申请学位论文与资料若有不实之处，本人承担一切相关责任。]
      v(30mm)
      grid(columns:(1fr,1fr),[本人签名：　　　　　　　　],[日期：　　　　　　　　])
    },head:running([论文诚信声明]))}
    if g("authorization_pdf")!=""{oni-embed-pdf-pages(g("authorization_pdf"),pages:(1,))}
    else{leaf({
      cen([学士论文版权使用授权书],n:18pt,font:zh-sans,w:"bold")
      v(14pt)
      [本学士论文作者完全了解北京交通大学有关保留、使用学士论文的规定。特授权北京交通大学可以将学士论文的全部或部分内容编入有关数据库进行检索，提供阅览服务，并采用影印、缩印或扫描等复制手段保存、汇编以供查阅和借阅。]
      cen([（保密的学位论文在解密后适用本授权说明）])
      v(30mm)
      grid(columns:(1fr,1fr),row-gutter:15pt,[学位论文作者签名：],[指导教师签名：],[签字日期：],[签字日期：])
    },head:running([版权使用说明书]))}
  }
  set heading(numbering:chapter,supplement:[章])
  show heading: it=>{
    let l=it.level
    set text(font:zh-sans,weight:"bold",size:(16pt,15pt,14pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(above:if l==1{18.4pt}else{11.5pt},below:11.5pt,sticky:true,it))
  }
  let header=context {
    let h=query(heading.where(level:1).before(here())).at(-1,default:none)
    let here-title=query(heading.where(level:1)).filter(x=>x.location().page()==here().page()).at(0,default:h)
    let title=if here-title==none{[]}else if here-title.numbering==none{here-title.body}else{
      [#numbering(here-title.numbering,..counter(heading).at(here-title.location()))　#here-title.body]
    }
    running(if on-body(here()){[正文]}else if title==[ABSTRACT]{[英文摘要]}else{title})
  }
  let recto()=pagebreak(weak:true)
  let title(t,c,listed:true)={
    recto();heading(t,numbering:none,outlined:listed);c
  }
  let kw(tag,x,sep)=if x.len()>0{
    v(5mm)
    block({set par(first-line-indent:0pt);strong(tag);x.join(sep)})
  }
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let body=nodes(slots.body)
  set page(..sheet,header:header,header-ascent:15mm,footer:folio,footer-descent:6.6mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots or "abstract-en" in slots or body.any(root){
    if "abstract" in slots{title([中文摘要],{strong([摘要：]);slots.abstract;kw([关键词：],meta.keywords_list,"；")})}
    if "abstract-en" in slots{
      show heading:set text(font:latin-serif)
      set text(font:latin-serif,lang:"en")
      title([ABSTRACT],{strong([ABSTRACT: ]);slots.at("abstract-en");kw([KEYWORDS: ],meta.keywords_en_list,"; ")})
    }
    if body.any(root){
      show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
        #text(it.body(),weight:if it.level==1{"bold"}else{"regular"})#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(fmt(it.element.location()),..counter(page).at(it.element.location()))
      ]))
      title([目　录],outline(title:none,depth:3,indent:2em),listed:false)
    }
  }
  recto()
  counter(page).update(1)
  [#metadata(none)<bjtu-body>]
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
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    let first=if appendix{items.position(root)}else{none}
    for (idx,x) in items.enumerate(){
      if first!=none and idx < first{continue}
      if root(x){
        recto();reset();n+=1
        if appendix{
          let prefix=if idx==first{items.slice(0,idx)}else{()}
          if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
          {set heading(numbering:(..xs)=>numbering("A.1",..xs.pos()));set figure(numbering:k=>numbering("A1",n,k));set math.equation(numbering:k=>[(#numbering("A1",n,k))]);prefix.join()}
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A1"}else{"1.1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[(#numbering(f,i,k))])
        x
      }
    }
  }
  if "design-basis" in slots or g("design_standard")!="" or g("design_standard_number")!=""{
    title([设计依据],{
      if g("design_standard")!=""{[规范名称：#g("design_standard")];parbreak()}
      if g("design_standard_number")!=""{[文号：#g("design_standard_number")];parbreak()}
      slots.at("design-basis",default:[])
    },listed:false)
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],render-bib(slots.bibliography,size:12pt,leading:11pt,entry-spacing:0pt))
  }
  if not anonymous and "acknowledgements" in slots{title([致　谢],slots.acknowledgements)}
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    if not xs.any(root){title([附　录],[]);reset()}
    series(xs,appendix:true)
  }
}
