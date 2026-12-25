#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let candidate=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let paper=(paper:"a4",margin:(top:30mm,bottom:25mm,x:29mm))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=seq(slots.body)
  let heads=body.any(x=>x!=none and x.func()==heading)
  let work=body.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let centered(t,size:16pt,font:zh-serif,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    text(t,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let note-mark(n)={
    let all-notes=query(footnote)
    let anchor=all-notes.find(f=>counter(footnote).at(f.location()).first()==n)
    let anchor-page=if anchor==none{here().page()}else{anchor.location().page()}
    let same=all-notes.filter(f=>f.location().page()==anchor-page)
    let k=same.position(f=>counter(footnote).at(f.location()).first()==n)
    numbering("①",if k==none{n}else{k+1})
  }
  let continued=(page,last)=>if page>0{context{
    let f=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if f!=none{
      align(right,text([续表 #numbering(f.numbering,..f.counter.at(f.location()))],size:10.5pt))
      v(5pt)
    }
  }}
  show:oni-academic-defaults.with(continued:continued)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(sticky:true,above:7pt,below:6pt,p.captions)
      p.body
    }else{
      p.body
      block(above:6pt,below:7pt,p.captions)
    }
    if p.note!=none{block(above:4pt,align(left,text(p.note,size:10.5pt)))}
    p.footnotes
  })
  set document(title:meta.title,author:if candidate==""{()}else{(candidate,)})
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  let field(t)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:4pt),centered(t,size:14pt))
  page(..paper,header:none,footer:none,numbering:none,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    v(30mm)
    align(center,image("wordmark.png",width:100%,alt:"广州南方学院校名标志"))
    v(12mm)
    centered([本科生毕业论文（设计）],size:24pt,bold:true)
    v(26mm)
    set text(size:14pt)
    grid(columns:(32mm,1fr),row-gutter:11pt,align:left+top,
      [题　　目：],field(meta.title),
      ..if not meta.is_blind{(
        [院　　系：],field(g("department")),
        [专　　业：],field(g("major")),
        [学生姓名：],field(candidate),
        [学　　号：],field(g("student_id")),
        [指导教师：],field([#g("supervisor") #g("supervisor_rank")]),
      )}else{()})
    v(1fr)
    centered(g("date"),size:16pt)
  })
  if not meta.is_blind and (work or has("declaration") or has("authorization")){
    page(..paper,header:none,footer:none,numbering:none,{
      centered([论文原创性声明],size:16pt,bold:true)
      v(8pt)
      if has("declaration"){s("declaration")}else{
        [本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究作出重要贡献的个人和集体（及其成果），均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
      }
      v(12pt)
      align(right,[本人签名：　　　　　　　　　])
      align(right,[日期：　　　　　　　　　])
      v(22pt)
      centered([论文授权使用声明],size:16pt,bold:true)
      v(8pt)
      if has("authorization"){s("authorization")}else{
        [本人完全了解广州南方学院有关保留、使用学位论文的规定，即：学校有权保留学位论文并向国家主管部门或其指定机构送交论文的电子版和纸质版；有权将学位论文用于非赢利目的的少量复制并允许论文进入学校图书馆、院系资料室被查阅；有权将学位论文的内容编入有关数据库进行检索；可以采用复印、缩印或其他方法保存学位论文；可以为存在馆际合作关系的兄弟高校用户提供文献传递服务和交换服务。]
        parbreak()
        [保密论文保密期满后，适用本声明。]
      }
      v(16pt)
      align(left,[本人签名：　　　　　　　　指导教师签名：])
      align(right,[日期：　　　　　　　　　])
    })
  }
  let folio(fmt)=context centered(numbering(fmt,counter(page).get().first()),size:9pt,font:latin-serif)
  if has("abstract") or has("abstract-en") or heads{
    counter(page).update(1)
    if has("abstract"){
      set page(..paper,header:none,footer:folio("I"),numbering:"I")
      centered(meta.title,size:16pt,bold:true)
      if not meta.is_blind{
        centered([#(if g("cohort")!=""{str(g("cohort"))+"级"}else{""})#g("major")　#(if candidate!=""{[姓名：#candidate]})　#(if g("supervisor")!=""{[指导老师：#g("supervisor")#g("supervisor_rank")]})],size:12pt)
      }
      v(20pt)
      {
        set par(first-line-indent:0pt)
        set text(font:zh-kai,size:12pt)
        // The visible marker is the real unnumbered outline heading.
        show heading:it=>text("[摘要] ",font:zh-sans,size:12pt,weight:"bold")
        heading([摘要],numbering:none,outlined:true)
        s("abstract")
        if meta.keywords_list.len()>0{
          v(22pt)
          text("[关键词] ",font:zh-sans,weight:"bold")
          meta.keywords_list.join("；")
        }
      }
      pagebreak(weak:true)
    }
    if has("abstract-en"){
      set page(..paper,header:none,footer:folio("I"),numbering:"I")
      set text(font:latin-serif,lang:"en",size:12pt)
      centered(g("title_en"),size:16pt,font:latin-serif,bold:true)
      if not meta.is_blind{
        centered([#(if g("major_en")!=""{[Major: #g("major_en")]})　#(if g("author_en")!=""{[Name: #g("author_en")]}else if candidate!=""{[Name: #candidate]})　#(if g("supervisor_en")!=""{[Supervisor: #g("supervisor_en")]})],size:12pt,font:latin-serif)
      }
      v(20pt)
      {
        set par(first-line-indent:0pt)
        show heading:it=>text("[Abstract] ",font:latin-serif,size:12pt,weight:"bold")
        heading([ABSTRACT],numbering:none,outlined:true)
        s("abstract-en")
        if meta.keywords_en_list.len()>0{
          v(22pt)
          strong([[Keywords] ])
          meta.keywords_en_list.join("; ")
        }
      }
      pagebreak(weak:true)
    }
    if heads{
      set page(..paper,header:none,footer:none,numbering:none)
      centered([目　录],size:16pt,bold:true)
      show outline.entry:set text(font:zh-serif,size:12pt)
      show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      outline(title:none,depth:2,indent:1em)
      pagebreak(weak:true)
    }
  }
  set page(..paper,header:if work{centered(meta.title,size:9pt);v(2pt);line(length:100%,stroke:.5pt)}else{none},footer:if work{folio("1")}else{none},numbering:if work{"1"}else{none})
  if work{counter(page).update(1);counter(footnote).update(0)}
  let fmt(..v)={
    let n=v.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else if n.len()==4{numbering("（1）",n.last())}
    else{numbering("①",n.last())}
  }
  set heading(numbering:fmt)
  show heading:set text(font:zh-serif,size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(font:zh-sans,size:14pt)
  show heading.where(level:1):set block(above:18pt,below:18pt,sticky:true)
  show heading.where(level:2):set text(font:zh-sans,size:14pt)
  show heading.where(level:2):set block(inset:(left:2em))
  show heading.where(level:3):set block(inset:(left:2em))
  show heading.where(level:4):set block(inset:(left:2em))
  let num(n)=[#counter(heading).get().first()-#n]
  show figure.where(kind:image):set figure(supplement:[图],numbering:num,gap:6pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:num,gap:6pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set math.equation(supplement:[式],numbering:x=>[（#num(x)）],number-align:right)
  set footnote(numbering:note-mark)
  set footnote.entry(indent:0pt)
  show footnote.entry:it=>context{
    let l=it.note.location()
    set text(font:zh-serif,size:10.5pt)
    set par(first-line-indent:0pt,hanging-indent:1.5em,leading:3pt,spacing:0pt)
    [#link(l,note-mark(counter(footnote).at(l).first()))#h(.5em)#it.note.body]
  }
  let numeric=g("style") in (none,"","china-national-standard-gb-t-7714-2015-numeric")
  show link:it=>{
    show regex("\\[[0-9, –-]+\\]"):x=>if numeric{super(x)}else{x}
    it
  }
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  for x in body{
    if x==none{continue}
    if x.func()==heading and x.at("depth",default:1)==1{reset()}
    x
  }
  let end(t)={
    pagebreak(weak:true)
    show heading:set align(center)
    heading(t,numbering:none,outlined:true)
  }
  if has("bibliography"){
    end([参考文献])
    render-bib(slots.bibliography,size:12pt,leading:3pt,entry-spacing:3pt)
  }
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    show heading.where(level:1):set align(center)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[附录 #numbering("A",n.first())]}else{[附 #numbering("A1.1",..n)]}})
    let app-num(n)=numbering("A1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:x=>[（#app-num(x)）])
    let children=seq(s("appendix"))
    if not children.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){heading([附录 A],numbering:none,outlined:true)}
    for x in children{
      if x!=none and x.func()==heading and x.at("depth",default:1)==1{reset()}
      x
    }
  }
  if not meta.is_blind and has("acknowledgements"){end([致谢]);s("acknowledgements")}
}
