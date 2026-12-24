#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let professional = meta.at("professional",default:false)==true
  let level = meta.at("degree_level", default: "硕士")
  let title-en = meta.at("title_en", default: "")
  let discipline = meta.at("discipline", default: "")
  let direction = meta.at("research_direction", default: "")
  let classification = meta.at("classification", default: "")
  let secrecy = meta.at("secrecy", default: "")
  let names = if meta.is_blind {()} else {meta.authors.map(a => a.name)}
  let cover-label = [#level#[]学位论文]
  let running-label = [浙江大学#level#[]学位论文]
  let margins = (x: 2.5cm, top: 3cm, bottom: 2.5cm)
  let double-sided = meta.at("double_sided", default: true)
  let serif=latin-serif+zh-serif
  let fangsong=zh-fangsong
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let field(label, value) = if value != "" { block(width: 100%)[#label：#value] }
  set document(title: meta.title, author: names)
  set text(font: fangsong, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 9.6pt, spacing: 9.6pt, first-line-indent: (amount: 2em, all: true))
  let cover = meta.at("cover_pdf", default: "")
  if meta.is_blind and g("blind_cover_pdf")!=""{oni-embed-pdf-pages(g("blind_cover_pdf"))}
  else if cover != "" and not meta.is_blind {
    oni-embed-pdf-pages(cover)
  } else {
    page(paper: "a4", margin: margins, header: none, footer: none)[
      #set par(first-line-indent: 0pt, justify: false, spacing: 10pt, leading: 0.33em)
      #grid(columns: (1fr, 1fr), gutter: 10pt,
        field("分类号", classification), align(right, [单位代码：10335]),
        field("密级", secrecy), align(right, if not meta.is_blind { field("学号", meta.at("student_id", default: "")) }))
      #v(0.7fr)
      #align(center)[
        #image("wordmark.png", width: 6cm)
        #v(1em)
        #text(font: fangsong, size: 24pt, weight: "bold", cover-label)
        #v(12pt)
        #image("seal.png", width: if professional { 2.65cm } else { 2.25cm })
        #if professional { v(10pt); text(font: fangsong, size: 24pt, weight: "bold")[（专业学位）] }
        #v(1em)
        #block(width: 84%, align(left, [
          #text(font: fangsong, size: 14pt, weight: "bold")[中文论文题目：]
          #text(font: fangsong, size: 18pt, weight: "bold", meta.title)
          #if title-en != "" {
            v(10pt)
            text(font: fangsong, size: 14pt, weight: "bold")[英文论文题目：]
            text(font: latin-serif, size: 16pt, weight: "bold", title-en)
          }
        ]))
      ]
      #v(1fr)
      #align(center, block(width: 72%, align(left, text(font: fangsong, size: 14pt)[
        #if not meta.is_blind {
          field("申请人姓名", names.join("、"))
          field(if professional { "校内导师（组）" } else { "指导教师" }, meta.at("supervisor", default: ""))
          field(if professional { "行业导师" } else { "合作导师" }, meta.at("co_supervisor", default: ""))
        }
        #if professional {
          let area = meta.at("professional_field", default: "")
          field("专业学位类别、领域", (discipline, area).filter(value => value != "").join("、"))
        } else { field("专业名称", discipline) }
        #field("研究方向", direction)
        #if professional { field("培养类型", meta.at("training_track", default: "")) }
        #if not meta.is_blind {
          field("所在学院", meta.at("school", default: ""))
          field("论文提交日期", meta.at("deposit_date", default: ""))
        }
      ])))
      #v(0.55fr)
    ]
  }
  let section(title, content, outlined: true) = {
    pagebreak(weak: true)
    heading(numbering: none, outlined: outlined, title)
    content
  }
  show heading: set text(font: fangsong, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): set text(size: 15pt)
  show heading.where(level: 1): set block(above: 18pt, below: 18pt)
  show heading.where(level: 2): set text(size: 14pt)
  show heading.where(level: 2): set block(above: 12pt, below: 6pt)
  show heading.where(level: 3): set text(size: 12pt)
  show heading.where(level: 3): set block(above: 10pt, below: 5pt)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10.5pt)
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent: 0pt, justify: false)
  show figure.caption: set figure.caption(separator: h(1em))
  show table: set text(size: 10.5pt)
  show figure.where(kind:table):f=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      let n=if repr(t.columns).starts-with("("){t.columns.len()}else{t.columns}
      let first=if h==none{none}else{h.at("children",default:()).at(0,default:none)}
      let added=first!=none and first.func()==table.cell and first.at("inset",default:auto)==0pt and first.at("colspan",default:1)==n
      if h==none or h.func()!=table.header or added{t}else{
        let cont=table.cell(colspan:n,inset:0pt,context{
          if here().page()>f.location().page() and f.caption!=none{
            set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
            block(inset:(bottom:5pt),align(center,text(font:serif,size:10.5pt,[表 #numbering(f.numbering,..f.caption.counter.at(f.location()))（续） #f.caption.body])))
          }
        })
        table(columns:t.columns,rows:t.rows,inset:t.inset,align:t.align,stroke:none,table.header(cont,table.hline(stroke:.9pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.9pt))
      }
    }
    f
  }
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 0.25em)
  let head(fixed: none,last:none) = context {
    let page-no = here().page()
    let headers = query(heading.where(level: 1)).filter(h => h.location().page() <= page-no)
    let title = if fixed != none { fixed } else if headers.len() > 0 {
      let h = headers.last()
      if h.numbering == none { h.body }
      else { [#numbering(h.numbering, ..counter(heading).at(h.location()))　#h.body] }
    }
    let final=query(<zju-front-last>).at(0,default:none)
    if last==none or final==none or page-no <= final.location().page(){
      set text(font:serif,size:9pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      grid(columns:(auto,1fr),gutter:12pt,running-label,align(right,title))
      v(2pt);line(length:100%,stroke:.65pt)
    }
  }
  let foot(num) = context {
    let edge = if not double-sided { center } else if calc.odd(here().page()) { right } else { left }
    let final=query(<zju-front-last>).at(0,default:none)
    if num!="I" or final==none or here().page() <= final.location().page(){
      align(edge,text(font:serif,size:9pt,counter(page).display(num)))
    }
  }
  let bare(x)=page(paper:"a4",margin:margins,header:none,footer:none,numbering:none,x)
  let underline()=box(width:6em,stroke:(bottom:.5pt))[ ]
  let cn-title=meta.title
  let form(is-en)=bare({
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    align(center,text(font:if is-en{latin-serif}else{fangsong},size:if is-en{16pt}else{18pt},weight:"bold",if is-en{title-en}else{cn-title}))
    v(21pt)
    let a=if is-en{[Author’s signature:]}else{[论文作者签名：]}
    let b=if is-en{[Supervisor’s signature:]}else{[指导教师签名：]}
    align(center,grid(columns:(auto,auto),row-gutter:9pt,column-gutter:11pt,a,underline(),b,underline()))
    v(1fr)
    let suffix=if is-en{"_en"}else{""}
    let rev=g("reviewers"+suffix).split("\n").filter(x=>x!="")
    let com=g("committee"+suffix).split("\n").filter(x=>x!="")
    align(center,block(width:85%,{
      for (i,n) in rev.enumerate(){block([#if is-en{[Thesis reviewer]}else{[论文评阅人]} #(i+1)：#n],below:8pt)}
      v(12pt)
      let chairman=g("chair"+suffix)
      if chairman!=""{block([#if is-en{[Chair of oral defence]}else{[答辩委员会主席]}：#chairman],below:8pt)}
      for (i,n) in com.enumerate(){block([#if is-en{[Committee member]}else{[委员]} #(i+1)：#n],below:8pt)}
    }))
    v(1fr)
    if g("defense"+suffix)!=""{align(center,[#if is-en{[Date of oral defence: ]}else{[答辩日期：]}#g("defense"+suffix)])}
  })
  if not meta.is_blind{
    if s("title-page")!=[]{bare(s("title-page"))}else{form(false)}
    if s("title-page-en")!=[]{bare(s("title-page-en"))}
    else if title-en!="" and (level=="博士" or g("english_title_page")==true){form(true)}
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"))}
    else if s("declaration")!=[]{bare(s("declaration"))}
    else{
      bare({
        align(center,text(font:fangsong,size:16pt,weight:"bold")[浙江大学研究生学位论文独创性声明]);v(20pt)
        [本人声明所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得浙江大学或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示谢意。]
        v(22pt);align(center,[学位论文作者签名：#underline()　签字日期：#underline()])
        v(35pt)
        align(center,text(font:fangsong,size:16pt,weight:"bold")[学位论文版权使用授权书]);v(20pt)
        [本学位论文作者完全了解浙江大学有权保留并向国家有关部门或机构送交本论文的复印件和磁盘，允许论文被查阅和借阅。本人授权浙江大学可以将学位论文的全部或部分内容编入有关数据库进行检索和传播，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文。]
        parbreak()
        [（保密的学位论文在解密后适用本授权书）]
        v(20pt);grid(columns:(1fr,1fr),row-gutter:6pt,[学位论文作者签名：#underline()],[导师签名：#underline()],[签字日期：#underline()],[签字日期：#underline()])
      })
    }
  }
  set page(paper: "a4", margin: margins, header: head(last:<zju-front-last>), footer: foot("I"))
  counter(page).update(1)
  if "acknowledgements" in slots and not meta.is_blind {
    set page(header: head(fixed: [致谢],last:<zju-front-last>))
    section([致谢], slots.acknowledgements)
  }
  if s("errata")!=[] and not meta.is_blind{section([勘误],s("errata"))}
  if s("preface")!=[]{section([前言],s("preface"))}
  if "abstract" in slots {
    set page(header: head(fixed: [摘要],last:<zju-front-last>))
    section([摘要], slots.abstract)
    if meta.keywords_list.len() > 0 { parbreak(); [*关键词：*#meta.keywords_list.join("；")] }
    pagebreak(weak: true)
  }
  if "abstract-en" in slots {
    set page(header: head(fixed: [Abstract],last:<zju-front-last>))
    set text(font: latin-serif, lang: "en")
    show heading: set text(font: latin-serif)
    section([Abstract], slots.at("abstract-en"))
    if meta.keywords_en_list.len() > 0 { parbreak(); [*Keywords:* #meta.keywords_en_list.join("; ")] }
    pagebreak(weak: true)
  }
  set page(header: head(fixed: [目次],last:<zju-front-last>))
  heading(numbering: none, outlined: false)[目次]
  context{
    let main=query(<zju-main>).first().location().page()
    for x in query(heading).filter(h=>h.outlined and h.level<=3){
      let l=x.location();let n=counter(page).at(l).first()
      let k=if x.numbering==none{[]}else{numbering(x.numbering,..counter(heading).at(l))}
      block(width:100%,below:8pt,link(l,[
        #h((x.level - 1)*12pt)#if k!=[]{[#k#h(.45em)]}#x.body
        #h(.4em)#box(width:1fr,repeat[.])#h(.4em)#numbering(if l.page() < main{"I"}else{"1"},n)
      ]))
    }
  }
  for option in ((field: "list_of_figures", kind: image, title: [插图清单]), (field: "list_of_tables", kind: table, title: [附表清单])) {
    if meta.at(option.field, default: false) {
      pagebreak(weak: true)
      heading(numbering: none, option.title)
      outline(title: none, target: figure.where(kind: option.kind))
    }
  }
  if "symbols" in slots { section([缩写、符号与术语], slots.symbols) }
  [#metadata(none)<zju-front-last>]
  if double-sided{pagebreak(weak:true,to:"odd")}else{pagebreak(weak:true)}
  set page(header: head(), footer: foot("1"))
  counter(page).update(1);[#metadata(none)<zju-main>]
  counter(heading).update(0)
  let chap(doc, appendix: false) = {
    set heading(numbering: (..v) => {
      let ns = v.pos()
      if appendix and ns.len() == 1 { [附录 #numbering("A", ns.first())] }
      else { numbering(if appendix { "A.1" } else { "1.1" }, ..ns) }
    })
    let pending = ()
    let chapter = 0
    let render(items, prefix) = {
      let seq(n) = if prefix == 0 { str(n) } else { numbering(if appendix { "A.1" } else { "1.1" }, prefix, n) }
      show figure.where(kind: image): set figure(supplement: [图], numbering: seq)
      show figure.where(kind: table): set figure(supplement: [表], numbering: seq)
      set math.equation(numbering: n => [(#seq(n))], supplement: [式])
      items.join()
    }
    let nodes=if doc.func()==[].func(){doc.children}else{(doc,)}
    if appendix{
      let first=nodes.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.at("outlined",default:true))
      if first==none{pagebreak(weak:true);heading([附录 A],numbering:none);chapter=1}
      else if first>0{let intro=nodes.slice(0,first);let anchor=if intro.len()>0 and repr(intro.last().func())=="context"{(intro.pop(),)}else{()};nodes=anchor+(nodes.at(first),)+intro+nodes.slice(first+1)}
    }
    for node in nodes {
      if node.func() == heading and node.at("depth", default: 1) == 1 and node.at("outlined", default: true) {
        render(pending, chapter)
        pending = ()
        chapter += 1
        pagebreak(weak: true)
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        node
      } else { pending.push(node) }
    }
    render(pending, chapter)
  }
  chap(slots.body)
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    section([参考文献],{
      set text(size:10.5pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      render-bib((slots.at("bib_manual", default: none)))
      for e in slots.bib_entries{block(width:100%,breakable:true,below:6pt,{
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,e.body)}
      })}
    })
  }
  if "appendix" in slots {
    counter(heading).update(0)
    chap(slots.appendix, appendix: true)
  }
  if s("index")!=[]{section([索引],s("index"))}
  if not meta.is_blind {
    if "biography" in slots { section([作者简历], slots.biography) }
    if "publications" in slots { section([攻读学位期间取得的研究成果], slots.publications) }
  } else if "publications-blind" in slots {
    section([攻读学位期间取得的研究成果], slots.at("publications-blind"))
  }
}
