
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let ug=false
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let a=if blind{()}else{meta.authors.map(x=>x.name)}
  let authors=a.join("、")
  let face=zh-serif
  let en=latin-serif
  let hei=zh-sans
  let is-double=false
  let a4=(paper:"a4",margin:if is-double{(inside:35mm,outside:25mm,top:30mm,bottom:25mm)}else{(left:35mm,right:25mm,top:30mm,bottom:25mm)})
  let covers=(paper:"a4",margin:(x:34mm,y:32mm))
  let fmt(c,n:16pt,f:face,w:"bold")=text(c,font:f,size:n,weight:w)
  let centered(c,n:16pt,f:face,w:"bold")=align(center,block({
    set par(first-line-indent:0pt,leading:6pt,justify:false);fmt(c,n:n,f:f,w:w)
  }))
  let new()=pagebreak(weak:true)
  let leaf(c)=page(..covers,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let asset(k)=if p(k)!=""{oni-embed-pdf-pages(p(k),pages:(1,))}
  let rule(w)=box(width:w,line(length:100%,stroke:.45pt))
  let fill(c)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),align(center, {
    set par(leading:4pt,first-line-indent:0pt,justify:false);box(height:12pt);c
  }))
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let ch1(c)=c.func()==heading and c.depth==1
  let xs=nodes(slots.body)
  let render-num(..n)={let z=n.pos();if z.len()==1{numbering("1.",..z)}else{numbering("1.1",..z)}}
  let full-title=[#meta.title#if g("subtitle")!=""{linebreak();g("subtitle")}]
  let school=if blind{"XX大学"}else{"西南大学"}
  let school-en=if blind{"XX University"}else{"Southwest University"}
  let line-mode=(left+horizon,center+horizon)

  let cover-label=[#g("degree_category")硕士学位论文]
  let contribution=[本学位论文是作者在导师指导下独立完成的研究工作及取得的研究成果，恪守学术诚信，遵守学术准则。对本研究及学位论文撰写曾做出贡献的老师、朋友、同仁在文中作了明确说明并表示衷心感谢。]
  let grant=[
    本学位论文作者完全了解#(school)有关保留、使用学位论文的规定，有权保留并向国家有关部门或机构送交论文的复印件和磁盘，允许论文被查阅和借阅。本人授权#(school)研究生院可以将学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文。
  ]

  show:oni-academic-defaults
  set document(title:meta.title,author:a)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:10pt,spacing:10pt,justify:true)
  set heading(numbering:render-num)
  show heading:h=>{
    let d=h.level
    let n=(15pt,14pt,12pt).at(d - 1,default:12pt)
    let type=hei
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    align(if d==1{center}else{left},block(sticky:true,above:if d==2{22pt}else{10pt},below:if d==2{10pt}else{2pt},fmt(h,n:n,f:type)))
  }
  let mark-slot(c)=heading(c,numbering:none,supplement:[SWU abstract outline])
  show heading.where(supplement:[SWU abstract outline]):h=>box(width:0pt,height:0pt)
  let footer(k)=context{
    let end=query(<swu-front-end-symbols>).at(0,default:query(<swu-front-end>).at(0,default:none))
    if k!="I" or end==none or here().page()<=end.location().page(){
      align(if not is-double{center}else if calc.odd(here().page()){right}else{left},
      fmt(counter(page).display(k),n:9pt,f:en,w:"regular"))
    }
  }
  let label-wide=[#school#cover-label]
  let main-head=if blind{none}else{centered(label-wide,n:9pt,w:"regular")}
  let abs-head(title)=none
  let cover-rows=if ug{(("学　　院：",p("college")),("专　　业：",g("major")),
    ("姓　　名：",authors),("学　　号：",p("student_id")),("指导教师：",p("advisor")),("答辩日期：",p("defense_date")))}
    else{(("论文作者：",authors),("指导教师：",p("advisor")),("专业领域：",g("major")),
      ("研究方向：",g("research_area")),("提交日期：",p("submit_date")),("答辩日期：",p("defense_date")),("授予单位：",school))}
  let cover-body()={
    grid(columns:(1fr,1fr),align:(left,right),
      if blind {box(width:32mm,height:32mm)}else{image("badge.png",width:32mm)},
      {
        set text(size:10.5pt)
        if g("classification")!=""{[分类号：#g("classification")];linebreak()}
        if blind{
          if g("review_code")!=""{[学　号：#g("review_code")]}
        }else{[单位代码：10635];linebreak();[学　号：#g("student_id")]}
      })
    v(5mm)
    if blind{centered(school,n:26pt,f:hei)}else{align(center,image("wordmark.png",width:59mm))}
    v(5mm);centered(cover-label,n:28pt,f:hei,w:"regular")
    v(8mm);centered(full-title,n:22pt,w:"regular")
    v(11mm)
    set text(size:14pt)
    align(center,block(width:113mm,grid(columns:(29mm,1fr),row-gutter:4.5pt,align:line-mode,
      ..cover-rows.map(((k,v))=>(k,fill(v))).flatten())))
    v(9mm)
    if not ug{centered([中国·重庆],n:13pt,w:"regular");v(4mm)}
    centered(p("date"),n:13pt,w:"regular")
  }
  if p("cover_pdf")!=""{asset("cover_pdf")}else{leaf(cover-body())}
  let marks()={
    let sig(label)=[#label 签名：#rule(65pt)]
    let date=[签名日期：#rule(26pt)年#rule(15pt)月#rule(15pt)日]
    if ug{align(right,sig([作者]));v(6pt);align(right,date)}
    else{grid(columns:(1fr,1fr),column-gutter:22pt,row-gutter:14pt,sig([作者]),sig([导师]),date,date)}
  }
  if p("statement_pdf")!=""{asset("statement_pdf")}
  else if not blind or not ug{leaf({
    set text(size:12pt);set par(leading:7pt)
    centered(if ug{[独 创 声 明]}else{[独创性声明]},n:18pt);v(14pt)
    if not ug{[学位论文题目：#meta.title];v(8pt)}
    contribution
    v(14pt);marks();v(23pt)
    centered(if ug{[毕业论文（设计）使用授权声明]}else{[学位论文版权使用授权书]},n:18pt);v(14pt)
    grant
    if not ug{v(7pt);[本论文公开时间：□获学位当年；□推迟1年；□推迟2年。]}
    v(15pt);marks()
  })}
  let is-main(pos)={let m=query(<swu-main>).at(0,default:none);m!=none and pos.page()>=m.location().page()}
  set page(..a4,header:none,footer:footer("I"),footer-descent:5mm,numbering:none)
  counter(page).update(1)
  if xs.any(ch1){
    centered([目#h(4em)录],n:18pt,f:hei);v(34pt)
    show outline.entry:it=>{
      let pos=it.element.location()
      link(pos,it.indented(it.prefix(),[
        #set text(font:face,size:if it.level==1{12pt}else{10.5pt})
        #it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)
        #context fmt(numbering(if is-main(pos){"1"}else{"I"},..counter(page).at(pos)),n:12pt,f:en,w:"regular")
      ]))
    }
    set par(first-line-indent:0pt,leading:10pt,justify:false)
    outline(title:none,depth:2,indent:1em)
    new()
  }
  if "abstract" in slots{
    set page(..a4,header:abs-head([摘　要]),header-ascent:7mm,footer:footer("I"),footer-descent:5mm,numbering:none)
    mark-slot([摘要])
    if ug{
      centered(full-title,n:18pt,f:hei);v(8pt)
      if not blind and authors!=""{centered(authors,n:12pt,w:"regular")}
      if p("author_affiliation")!=""{centered(p("author_affiliation"),n:12pt,w:"regular")}
      v(11pt);par([#strong([摘　要：])#slots.abstract])
    }else{centered([摘　要],n:18pt,f:hei);v(12pt);slots.abstract}
    if meta.keywords_list.len()>0{v(7pt);par([#strong([关键词：])#meta.keywords_list.join("；")])}
    if not ug{if not ("abstract-en" in slots){[#metadata(none)<swu-front-end>]};new()}
  }
  if "abstract-en" in slots{
    set page(..a4,header:abs-head([ABSTRACT]),header-ascent:7mm,footer:footer("I"),footer-descent:5mm,numbering:none)
    mark-slot([ABSTRACT])
    v(10pt)
    {set text(font:en,lang:"en")
    if ug{
      if g("title_en")!=""{centered(g("title_en"),n:18pt,f:en)}
      if p("author_en")!=""{centered(p("author_en"),n:12pt,f:en,w:"regular")}
      if p("author_affiliation_en")!=""{centered(p("author_affiliation_en"),n:12pt,f:en,w:"regular")}
      v(8pt);par([*Abstract: *#slots.at("abstract-en")])
    }else{if g("title_en")!=""{centered(g("title_en"),n:18pt,f:en)}
      if p("author_en")!=""{centered(p("author_en"),n:12pt,f:en,w:"regular")}
      if p("advisor_en")!=""{centered([Directed by #p("advisor_en")],n:12pt,f:en,w:"regular")}
      v(8pt);centered([ABSTRACT],n:18pt,f:en);v(12pt);slots.at("abstract-en")}
    if meta.keywords_en_list.len()>0{v(7pt);par([*Keywords:* #meta.keywords_en_list.join("; ")])}}
    [#metadata(none)<swu-front-end>];new()
  }
  if "symbols" in slots{
    centered([主要符号和缩略词注释表],n:18pt,f:hei);v(8pt);slots.symbols
    [#metadata(none)<swu-front-end-symbols>];new()
  }
  pagebreak(weak:true,to:"odd")
  set page(..a4,header:main-head,header-ascent:7mm,footer:context{let end=query(<swu-pro-end>).at(0,default:none); if end==none or here().page() < end.location().page(){footer("1")}},footer-descent:5mm,numbering:none)
  counter(page).update(1);[#metadata(none)<swu-main>]
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt,font:if ug{face}else{hei})
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:image):it=>align(center,block(width:86%,it))
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:4pt))
  show table:set text(font:face,size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let c=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.caption!=none and f.numbering!=none{block(width:100%,inset:(bottom:5pt),{
          centered([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) #f.caption.body（续）],n:10.5pt,w:"regular")
        })})
        table(columns:(1fr,)*n,table.header(c,table.hline(stroke:1.5pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    };f
  }
  set math.equation(supplement:[式],number-align:right)

  let ch=counter(heading)
  let fig-n=if ug{n=>context str(ch.get().at(0,default:1))+"-"+str(n)}else{"1"}
  show figure.where(kind:image):set figure(numbering:fig-n)
  show figure.where(kind:table):set figure(numbering:fig-n)
  set math.equation(numbering:if ug{n=>context [（#str(ch.get().at(0,default:1))-#str(n)）]}else{"(1)"})
  for item in xs{
    if ch1(item){
      if is-double and item.body==[文献综述]{pagebreak(weak:true,to:"odd")}else{new()}
      if ug{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    }
    item
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    new();heading([参考文献],numbering:none)
    let raw=slots.bib_entries
    let numeric=raw.any(e=>e.label!=none)
    let entries=if numeric{raw}else{raw.sorted(key:e=>e.at("order",default:e.index))}
    let labeled=if numeric{entries}else{entries.enumerate().map(((i,e))=>e+(label:[\[#(i + 1)\]],))}
    render-bib([#slots.at("bib_manual", default: none)#oni-bib-default(mode:"grid",entries:labeled)],size:10.5pt,leading:9.5pt,entry-spacing:0pt)
  }
  let ack()=if not blind and "acknowledgements" in slots{
    new();heading([致谢],numbering:none);slots.acknowledgements
  }
  if ug{ack()}
  if "appendix" in slots or ("acknowledgements" in slots and not blind) or ("publications" in slots and not blind){
    new();[#metadata(none)<swu-pro-end>]
  }
  if "appendix" in slots{
    set text(size:10.5pt);set par(leading:9.5pt)
    let extra=nodes(slots.appendix)
    let k=extra.position(ch1)
    if k!=none{
      let last=extra.slice(0,k).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
      let at=if last!=none and extra.at(last).func()==(context []).func(){last}else{k}
      extra=extra.slice(at,k)+(extra.at(k),)+extra.slice(0,at)+extra.slice(k+1)
      let ix=0
      for e in extra{
        if ch1(e){
          new();ix+=1
          counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
          let h=heading([附录 #numbering("A",ix)#h(.5em)#text(size:0pt)[ ]#e.body],numbering:none)
          let tag=e.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((ix,0))
        }else{
          let i=calc.max(1,ix);set heading(numbering:(..n)=>numbering("A.1",..n.pos()))
          let nr=n=>numbering("A",i)+"-"+str(n)
          show figure.where(kind:image):set figure(numbering:nr)
          show figure.where(kind:table):set figure(numbering:nr)
          e
        }
      }
    }else{new();heading([附录],numbering:none);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);show figure.where(kind:image):set figure(numbering:n=>"A-"+str(n));show figure.where(kind:table):set figure(numbering:n=>"A-"+str(n));slots.appendix}
  }
  if not ug{set text(size:12pt);set par(leading:8pt);ack()}
  if not blind and not ug and "publications" in slots{new();heading([在学期间所发表的文章],numbering:none);slots.publications}
}
