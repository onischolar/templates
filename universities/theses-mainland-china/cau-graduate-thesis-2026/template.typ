#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind = meta.is_blind
  let g(k) = meta.at(k, default: "")
  let private(k) = if blind { "" } else { g(k) }
  let degree = g("degree")
  let doctorate = degree in ("academic-doctor","professional-doctor")
  let pro = degree in ("professional-master","professional-doctor")
  let level = if doctorate { "博士" } else { "硕士" }
  let names = if blind { () } else { meta.authors.map(a => a.name) }
  let sheet = (paper:"a4", margin:(left:30mm,right:25mm,top:30mm,bottom:25mm))
  let mark = label("cau-current-section")
  let txt(c, size:12pt, font:zh-serif, weight:"regular") = text(c, size:size, font:font, weight:weight)
  let ctitle(c,size:16pt,font:zh-sans) = align(center,txt(c,size:size,font:font,weight:"bold"))
  let br() = pagebreak(weak:true)
  let part-title(c) = { [#metadata(c)#mark]; heading(c,numbering:none) }
  let present(k) = slots.at(k,default:none) not in (none,[])
  set document(title:meta.title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true))
  let plain(c) = page(..sheet,numbering:none,header:none,footer:none,{set par(justify:false,first-line-indent:0pt,leading:8pt,spacing:8pt);c})
  if not blind and g("spine_only")==true {
    return plain(align(center+horizon,stack(dir:ttb,spacing:1pt,
      ..str(meta.title).clusters().map(x=>txt(x,size:10.5pt)),v(1fr),
      ..names.join("、").clusters().map(x=>txt(x,size:10.5pt)))))
  }
  if not blind {
    plain({
      grid(columns:(1fr,1fr), row-gutter:4pt,
        [分类号：#g("classification")],align(right,[单位代码：10019]),
        [密　级：#g("security")],align(right,[学　　号：#private("student_id")]))
      v(38pt,weak:true)
      align(center,image("cau-wordmark.jpg",alt:"中国农业大学校名",width:92mm))
      v(14pt)
      ctitle([#level#[]学位论文],size:22pt,font:zh-serif)
      v(14pt)
      ctitle(meta.title,size:22pt)
      if g("title_en")!=""{v(3pt);ctitle(g("title_en"),size:16pt,font:latin-serif)}
      v(35pt,weak:true)
      let rows=(
        ([研　究　生：],names.join("、")),([指 导 教 师：],private("supervisor")),
        ([合作指导教师：],private("co_supervisor")),
        ([申请学位门类级别：],g("degree_field")),
        (if pro{[专 业 领 域 名 称：]}else{[专 业 名 称：]},g("major")),
        ([研 究 方 向：],g("direction")),([所 在 学 院：],g("college")),
      )
      align(center,block(width:137mm,grid(columns:(53mm,1fr),row-gutter:6pt,
        ..rows.map(((k,val))=> (k,block(width:100%,inset:(bottom:2pt),stroke:(bottom:0.5pt),align(center,val)))).flatten())))
      if private("cover_date")!=""{v(21pt);ctitle(private("cover_date"),size:14pt,font:zh-serif)}
    })
    if private("declaration_pdf")!="" {oni-embed-pdf-pages(private("declaration_pdf"),pages:(1,))}
    else {plain({
      v(32pt);ctitle([独 创 性 声 明]);v(19pt)
      set par(justify:true,leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true))
      [本人声明所呈交的学位论文是我个人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中已经注明引用、已经声明生成式人工智能使用情况和致谢的内容外，论文中不包含其他人已经发表或撰写过的研究成果，不包含使用生成式人工智能直接生成的内容，也不包含本人为获得中国农业大学或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表达了谢意。]
      v(22pt);align(left,[学位论文作者签名：　　　　　　　　时间：　　年　月　日])
      v(36pt);ctitle([关于学位论文使用授权的说明]);v(17pt)
      [本人完全了解中国农业大学有关保留、使用学位论文的规定。本人同意中国农业大学有权保存及向国家有关部门和机构送交论文的纸质版和电子版，允许论文被查阅和借阅。]
      parbreak()
      [（保密的学位论文在解密后应遵守此协议）]
      v(22pt);align(left,[学位论文作者签名：　　　　　　　　时间：　　年　月　日])
      v(16pt);align(left,[导师签名：　　　　　　　　　　　　时间：　　年　月　日])
    })}
  }
  let header = context {
    let here-page = here().page()
    let last = query(mark).filter(m=>m.location().page()<=here-page).last(default:none)
    if last!=none {
      block(width:100%,{
        set text(font:zh-serif,size:9pt)
        set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:2pt)
        grid(columns:(auto,1fr),column-gutter:8pt,[中国农业大学#level#[]学位论文],align(right,last.value))
        v(1.4pt);line(length:100%,stroke:1.5pt);v(1pt);line(length:100%,stroke:0.5pt)
      })
    }
  }
  let fmt(..ns) = { let n=ns.pos();if n.len()==1{[第#numbering("一",n.first())章]}else{numbering("1.1",..n)} }
  let parahead(hd) = context {
    let d=hd.level
    let prefix=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(.6em)]}
    let words=prefix+hd.body
    if d==1 and hd.numbering!=none{[#metadata(words)#mark]}
    set par(justify:false,first-line-indent:0pt,leading:6pt,spacing:6pt)
    block(width:100%,sticky:true,above:14pt,below:14pt,
      align(if d==1{center}else{left},txt(words,font:zh-sans,weight:"bold",size:(16pt,14pt,12pt).at(d - 1,default:12pt))))
  }
  set heading(numbering:fmt)
  show heading: parahead
  show figure.caption: set text(font:zh-sans,size:10.5pt)
  show figure.caption: set par(justify:false,first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:table): set figure.caption(position:top)
  show table: set text(font:zh-serif,size:10.5pt)
  show footnote.entry: set text(size:9pt)
  let contents(title) = {
    [#metadata(title)#mark]
    outline(title:title,depth:2)
  }
  let sec(title,body) = {br();part-title(title);body}
  let body=slots.at("body",default:[])
  let bparts=if body.func()==[].func(){body.children}else{(body,)}
  let has-chapter=bparts.any(b=>b.func()==heading and b.depth==1)
  {
    set page(..sheet,header:header,header-ascent:8pt,footer-descent:9pt,numbering:"I",number-align:center+bottom,
      footer:context align(center,txt(counter(page).display("I"),size:9pt)))
    counter(page).update(1)
    if present("abstract") {
      part-title([摘　要]);slots.abstract
      if meta.keywords_list.len()>0{parbreak();[#strong[关键词：]#meta.keywords_list.join("，")]}
      br()
    }
    if present("abstract-en") {
      part-title([Abstract]);slots.at("abstract-en")
      if meta.keywords_en_list.len()>0{parbreak();[#strong[Keywords: ]#meta.keywords_en_list.join(", ")]}
      br()
    }
    if has-chapter{contents([目　录]);if g("list_figures_tables")==true{
      br(); [#metadata([插图和附表清单])#mark]
      outline(title:[插图清单],target:figure.where(kind:image))
      outline(title:[附表清单],target:figure.where(kind:table))
    }}
    if present("symbols"){sec([主要符号表],slots.symbols)}
  }
  set page(..sheet,header:header,header-ascent:8pt,footer-descent:9pt,numbering:"1",number-align:center+bottom,
    footer:context align(center,txt(counter(page).display("1"),size:9pt)))
  counter(page).update(1)
  {
    show heading.where(level:1): h => {br();h}
    body
  }
  if present("bibliography"){sec([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:5pt))}
  if not blind and present("acknowledgements"){sec([致　谢],slots.acknowledgements)}
  if present("appendix"){
    br()
    counter(heading).update(0)
    let app-num(..ns)={let n=ns.pos();if n.len()==1{[附录 #numbering("A",n.first())]}else{numbering("A.1",..n)}}
    set heading(numbering:app-num)
    [#metadata([附录])#mark]
    show heading.where(level:1): h => {br();h}
    slots.appendix
  }
  if not blind and present("author-bio"){sec([作者简介],slots.at("author-bio"))}
}
