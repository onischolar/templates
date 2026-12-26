#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let m(k)={let value=meta.at(k,default:"");if value==none{""}else{value}}
  let s(k)=slots.at(k,default:none)
  let p(k)=s(k) not in (none,[],[ ])
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name).filter(v=>v!=none and v!="")}
  let nodes(c)=if c.has("children"){c.children}else{(c,)}
  let continuation(page,last)=if page>0{context{
    let f=query(figure.where(kind:table).before(here())).last(default:none)
    if f!=none{
      block(width:100%,inset:(bottom:5pt),align(right,[续表 #numbering(f.numbering,..f.counter.at(f.location()))]))
    }
  }}
  show: oni-academic-defaults.with(continued:continuation)
  set document(title:m("title"),author:names)
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:31.7mm,right:31.7mm),numbering:none)
  set text(font:zh-fangsong,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt)
  let centered(t,fs:12pt,face:zh-fangsong)=block(width:100%,above:12pt,below:12pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:20pt-fs,spacing:20pt-fs)
    align(center,text(t,font:face,size:fs,weight:"bold"))
  })
  if not meta.is_blind and (m("title")!="" or names.len()>0 or ("department","major","supervisor","date").any(k=>m(k)!="")){
    align(center,{
      v(40mm)
      centered(m("title"),fs:18pt,face:zh-serif)
      v(1fr)
      set text(font:zh-serif,size:15pt,weight:"bold")
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      for x in (("学生姓名",names.map(str).join("、")),("二级学院",m("department")),("专业",m("major")),("导师姓名",m("supervisor")),("完成时间",m("date"))){
        if x.last() not in ("",none,[],[ ]){block(width:100%,align(center,[#x.first()： #x.last()]))}
      }
      v(40mm)
    })
    pagebreak(weak:true)
  }
  for (key,title) in (("task","毕业论文（设计）任务书"),("proposal","毕业论文（设计）开题报告")){
    if p(key){centered(title);s(key);pagebreak(weak:true)}
  }
  if p("abstract"){
    centered(m("title"),fs:15pt,face:zh-serif)
    centered([摘　要])
    {set text(weight:"bold");s("abstract")}
    if meta.keywords_list.len()>0{v(12pt);set par(first-line-indent:0pt);strong([关键词：#meta.keywords_list.join("，")])}
    pagebreak(weak:true)
  }
  if p("abstract-en"){
    if m("title_en")!=""{centered(upper(m("title_en")),fs:15pt,face:latin-serif)}
    centered([ABSTRACT],face:latin-serif)
    {set text(font:latin-serif);s("abstract-en")}
    if meta.at("keywords_en_list",default:()).len()>0{v(12pt);set par(first-line-indent:0pt);[Keywords: #meta.keywords_en_list.join(", ")]}
    pagebreak(weak:true)
  }
  if nodes(slots.body).any(c=>c.func()==heading){
    centered([目　录]);{set par(first-line-indent:0pt,justify:false);outline(title:none,depth:3,indent:1em)}
    pagebreak(weak:true)
  }
  set page(numbering:"1",footer:context{set text(font:zh-serif,size:10.5pt);align(if calc.odd(counter(page).get().first()){right}else{left},counter(page).display("1"))})
  counter(page).update(1)
  set heading(numbering:"1.1.1")
  show heading:h=>{
    if h.level==1 and h.numbering!=none{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    set text(font:zh-fangsong,size:12pt,weight:if h.level<=2{"bold"}else{"regular"})
    set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:8pt)
    block(width:100%,above:8pt,below:if h.level<=2{20pt}else{8pt},sticky:true,
      if h.level==1{align(center,h)}else{align(left,if h.level>=3{[ #h]}else{h})})
  }
  let n(v)=[#counter(heading).get().first()-#v]
  set figure(numbering:n,gap:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption:set text(font:zh-fangsong,size:10.5pt,weight:"bold")
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:10.5pt,font:zh-fangsong)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:v=>[(#counter(heading).get().first()-#v)],supplement:[式])
  set footnote(numbering:page-footnotes("1"))
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  slots.body
  if p("bibliography") or p("bib_manual"){
    heading([参考文献],numbering:none)
    if slots.bib_entries.len()>0{if p("bib_manual"){s("bib_manual")};oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:8pt,entry-spacing:8pt)}else if p("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8pt,entry-spacing:8pt)}else{s("bib_manual")}
  }
  if p("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"附录 A.1")
    set figure(numbering:v=>[#numbering("A",counter(heading).get().first())-#v])
    set math.equation(numbering:v=>[(#numbering("A",counter(heading).get().first())-#v)])
    if not nodes(s("appendix")).any(c=>c.func()==heading and c.depth==1){heading([])}
    s("appendix")
  }
  if p("acknowledgements") and not meta.is_blind{heading([谢辞],numbering:none);s("acknowledgements")}
}
