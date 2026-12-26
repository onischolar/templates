#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let en=m("language")=="en"
  let candidate=if meta.is_blind {""}else{meta.authors.map(a=>a.name).first(default:"")}
  let private(k)=if meta.is_blind {""}else{m(k)}
  let title=m("title")
  let face=if en{latin-serif}else{zh-serif}
  let headface=if en{latin-serif}else{zh-strong}
  let sheet=(paper:"a4",margin:30mm)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=slots.body
  let chunks=seq(body)
  let chapters=chunks.any(x=>x.func()==heading)
  let work=body not in (none,[],[ ])
  let centered(c,size:15pt,face:headface,weight:"bold",leading:5pt)=block(width:100%,{
    set par(first-line-indent:0pt,leading:leading,spacing:0pt,justify:false)
    align(center,text(font:face,size:size,weight:weight,c))
  })
  set footnote(numbering:page-footnotes("①"))
  set footnote.entry(indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:13.5pt,leading:2pt,spacing:2pt,justify:true)
  show footnote.entry:set super(typographic:false,baseline:0pt,size:1em)
  show footnote:it=>{
    set super(typographic:false,baseline:0pt,size:1em)
    it
  }
  let blank()={
    let now=here().page()
    query(<uestc-front-end>).any(x=>calc.odd(x.location().page()) and now==x.location().page()+1)
  }
  let header-line(c)=block(width:100%,{
    set text(font:face,size:10.5pt,hyphenate:false)
    set par(first-line-indent:0pt,justify:false,leading:1pt,spacing:0pt)
    align(center,c)
    v(2pt)
    line(length:100%,stroke:.5pt)
  })
  let front-header(c)=context {if not blank(){header-line(c)}}
  let front-footer= context {if not blank(){align(center,text(font:latin-serif,size:9pt,counter(page).display("I")))}}
  let front-next()={
    [#metadata(none) <uestc-front-end>]
    pagebreak(to:"odd",weak:true)
    context {
      let prev=query(selector(<uestc-front-end>).before(here())).last(default:none)
      if prev!=none and calc.odd(prev.location().page()){counter(page).update(n=>n - 1)}
    }
  }
  let plain(c)={
    if c==[ ]{" "}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  }
  let trim-header(c)=context {
    let t=plain(c)
    let max-width=150mm
    let f=it=>measure(text(font:face,size:10.5pt,it)).width
    if f(t)<=max-width{t}else{
      let tokens=if t.contains(" "){t.split(" ")}else{t.clusters()}
      let sep=if t.contains(" "){" "}else{""}
      let keep=""
      for token in tokens{
        let next=if keep==""{token}else{keep+sep+token}
        if f(next+"…")>max-width{break}
        keep=next
      }
      keep+"…"
    }
  }
  let body-header=context {
    let now=here().page()
    let current=query(heading.where(level:1)).filter(h=>h.location().page()<=now).last(default:none)
    let school=if en{[Bachelor Thesis of University of Electronic Science and Technology of China]}else{[电子科技大学学士学位论文]}
    let h=if calc.even(now) or current==none {school}else{
      let n=if current.numbering==none{[]}else{numbering(current.numbering,..counter(heading).at(current.location()))}
      [#n #current.body]
    }
    header-line(trim-header(h))
  }
  let body-footer=context align(center,text(font:latin-serif,size:9pt,counter(page).display("1")))
  set document(title:title,author:if candidate==""{()}else{(candidate,)})
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt)
  page(..sheet,numbering:none,header:none,footer:none,background:none,{
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
    centered([电 子 科 技 大 学],size:24pt,face:zh-kai,weight:"regular")
    v(6pt)
    centered([UNIVERSITY OF ELECTRONIC SCIENCE AND TECHNOLOGY OF CHINA],size:10pt,face:latin-serif,weight:"regular")
    v(24pt)
    centered([学士学位论文],size:36pt,face:zh-serif)
    v(6pt)
    centered([BACHELOR THESIS],size:16pt,face:latin-serif)
    v(18pt)
    align(center,image("assets/logo.png",width:100pt,alt:"电子科技大学校徽"))
    v(36pt)
    set text(font:if en{latin-serif}else{zh-serif},size:16pt,weight:"bold")
    let field(c)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:4pt),{
      set par(first-line-indent:0pt,leading:8pt,spacing:0pt,justify:false)
      c
    })
    grid(columns:(auto,1fr),column-gutter:10pt,row-gutter:14pt,align:left+bottom,
      [论文题目],field(title),
      [学　　院],field(m("college")),
      [专　　业],field(m("major")),
      [学　　号],field(private("student_id")),
      [作者姓名],field(candidate),
      [指导教师],field(private("supervisor")),
    )
  })
  if not meta.is_blind and has("administrative"){page(..sheet,numbering:none,header:none,footer:none,s("administrative"))}
  if not meta.is_blind and (candidate!="" or has("declaration")){
    page(..sheet,numbering:none,header:none,footer:none,{
      if has("declaration"){s("declaration")}else{
        centered([电 子 科 技 大 学],size:20pt,face:zh-kai,weight:"regular")
        v(10pt)
        centered([毕业设计（论文）学术诚信声明],size:18pt,face:zh-strong)
        v(16pt)
        set text(font:zh-serif,size:14pt)
        set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt)
        [本人郑重声明：所呈交的毕业设计（论文），是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
        v(32pt)
        align(center,[作者签名：#h(24mm)])
        v(32pt)
        align(center,[日期：　　年　　月　　日])
      }
    })
  }
  let fronthead(t,f:headface)={
    v(24pt,weak:false)
    set block(above:24pt,below:18pt)
    centered(t,size:15pt,face:f)
  }
  if has("abstract") or has("abstract-en") or chapters or has("symbols"){
    pagebreak(to:"odd",weak:true)
    set page(..sheet,numbering:"I",header-ascent:6mm,footer-descent:6mm,header:none,footer:front-footer)
    counter(page).update(1)
    if has("abstract"){
      set page(header:front-header([摘要]))
      fronthead([摘要],f:zh-strong)
      {set text(font:zh-serif,size:12pt);s("abstract")}
      if meta.keywords_list.len()>0{parbreak();v(8pt);[ #text(font:zh-strong,weight:"bold",[关键词：])#meta.keywords_list.join("，")]}
      front-next()
    }
    if has("abstract-en"){
      set page(header:front-header([ABSTRACT]))
      fronthead([ABSTRACT],f:latin-serif)
      {set text(font:latin-serif,size:12pt);s("abstract-en");if meta.keywords_en_list.len()>0{parbreak();v(8pt);[ *Keywords:* #meta.keywords_en_list.join(", ")]}}
      front-next()
    }
    if chapters{
      set page(header:front-header(if en{[Contents]}else{[目录]}))
      fronthead(if en{[Contents]}else{[目 录]})
      show outline.entry:e=>{
        set text(font:if e.level==1{headface}else{face},size:12pt,weight:"regular")
        set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
        block(width:100%,above:0pt,below:0pt,e)
      }
      outline(title:none,depth:4,indent:12pt)
      front-next()
    }
    if has("symbols"){
      set page(header:front-header(if en{[List of Symbols]}else{[主要符号表]}))
      fronthead(if en{[List of Symbols]}else{[主要符号表]})
      s("symbols")
      front-next()
    }
  }
  if work or has("bibliography") or has("appendix") or has("acknowledgements") or has("foreign-original") or has("foreign-translation"){
    set page(..sheet,numbering:"1",header-ascent:6mm,footer-descent:6mm,header:body-header,footer:body-footer)
    counter(page).update(1)
    let chapter-numbering=(..ns)=>{let n=ns.pos();if n.len()==1{if en{[Chapter #n.first()]}else{[第#numbering("一",n.first())章]}}else{numbering("1.1",..n)}}
    set heading(numbering:chapter-numbering)
    show heading:set text(font:headface,size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
    show heading.where(level:1):set text(size:15pt)
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set par(leading:5pt)
    show heading.where(level:1):set block(above:24pt,below:18pt)
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:2):set par(leading:6pt)
    show heading.where(level:2):set block(above:18pt,below:6pt)
    show heading.where(level:3):set text(size:14pt)
    show heading.where(level:3):set par(leading:6pt)
    let chap-num=n=>[#counter(heading).get().first()-#n]
    show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[图]},numbering:chap-num,gap:6pt)
    show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]},numbering:chap-num,gap:6pt)
    show figure:set block(above:12pt,below:12pt)
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(font:face,size:10.5pt)
    show figure.caption:set par(first-line-indent:0pt,leading:9.5pt,spacing:0pt)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,it))
    show figure.where(kind:table):set figure.caption(position:top)
    set table(inset:4pt,align:left+top,stroke:.5pt)
    show table.cell:set text(font:face,size:10.5pt)
    show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    set math.equation(numbering:n=>[(#counter(heading).get().first()-#n)],number-align:right)
    show math.equation:set block(above:6pt,below:6pt)
    let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    let first=true
    let previous-heading=false
    for x in chunks{
      if x.func()==heading{
        if x.at("depth",default:1)==1{if not first{pagebreak(weak:true)};reset();first=false;previous-heading=false;v(24pt,weak:false)}
        if previous-heading{show heading:set block(above:0pt);x}else{x}
        previous-heading=true
      }else{x; if x!=[] and x!=parbreak(){previous-heading=false}}
    }
    let endhead(t)={
      pagebreak(weak:true)
      v(24pt,weak:false)
      show heading:it=>centered(it.body)
      heading(t,numbering:none,outlined:true)
      v(18pt)
    }
    if not meta.is_blind and has("acknowledgements"){endhead(if en{[Acknowledgements]}else{[致谢]});s("acknowledgements")}
    if has("bibliography"){
      endhead(if en{[References]}else{[参考文献]})
      render-bib(slots.bibliography,size:10.5pt,leading:9.5pt,entry-spacing:9.5pt)
    }
    if has("appendix"){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[ #if en{[Appendix]}else{[附录]} #numbering("A",n.first())]}else{numbering("A.1",..n)}})
      let app-num=n=>[#numbering("A",calc.max(1,counter(heading).get().first()))-#n]
      show figure.where(kind:image):set figure(numbering:app-num)
      show figure.where(kind:table):set figure(numbering:app-num)
      set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))-#n)])
      reset()
      let ap=seq(s("appendix"))
      if not ap.any(x=>x.func()==heading and x.at("depth",default:1)==1){v(24pt,weak:false);heading(if en{[Appendix]}else{[附录]},numbering:none,outlined:true);s("appendix")}else{
        let first-app=true
        for x in ap{
          if x.func()==heading and x.at("depth",default:1)==1{if not first-app{pagebreak(weak:true)};v(24pt,weak:false);reset();first-app=false}
          x
        }
      }
    }
    if has("foreign-original"){endhead(if en{[Foreign Literature Original]}else{[外文资料原文]});s("foreign-original")}
    if has("foreign-translation"){endhead(if en{[Foreign Literature Translation]}else{[外文资料译文]});s("foreign-translation")}
  }
}
