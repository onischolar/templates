#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show:oni-academic-defaults
  let b=meta.at("is_blind",default:false)
  let get(k)={let a=meta.at(k,default:"");if a==none{""}else{a}}
  let pv(k)=if b{""}else{get(k)}
  let names=if b{()}else{meta.authors.map(a=>a.name)}
  let use(k)={let x=slots.at(k,default:[]);if x==none{[]}else{x}}
  let cut()=pagebreak(weak:true)
  let ct(c,s:16pt,f:zh-serif)=block(width:100%,above:0pt,below:0pt,sticky:true,align(center,text(font:f,size:s,weight:"bold",c)))
  let folio(fmt)=context {let a=if calc.odd(here().page()){right}else{left};align(a,text(size:10.5pt,counter(page).display(fmt)))}
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(left:3cm,right:3cm,top:3cm,bottom:2.5cm),header:none,footer:none)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,justify:true,first-line-indent:(amount:2em,all:true))
  {
    set par(first-line-indent:0pt,justify:false)
    let label(k,v)=text(size:14pt,[#k#v])
    align(center,grid(columns:(1fr,1fr),align:center,row-gutter:12pt,
      label([中图分类号：],get("classification")),label([密级：],get("confidentiality")),
      label([UDC：],get("udc")),label([学号：],pv("student_id"))))
    v(70pt)
    align(center,grid(columns:(2cm,7cm),column-gutter:10pt,align:horizon,image("emblem.png",alt:"河南科技大学校徽",width:2cm),image("wordmark.png",alt:"河南科技大学中英文校名",height:2cm)))
    v(40pt)
    ct(if get("thesis_kind") == ""{[硕士学位论文]}else{get("thesis_kind")},s:36pt,f:zh-sans)
    v(44pt);ct(meta.title,s:18pt);v(38pt)
    for (k,vv) in (([学位申请人：],names.join("、")),([指导教师：],pv("supervisor")),([学科专业：],get("discipline")),([学位类别：],get("degree"))) {
      pad(left:88pt,grid(columns:(104pt,1fr),text(font:zh-sans,size:16pt,weight:"bold",k),text(size:16pt,vv)))
      v(9pt)
    }
    v(1fr);ct(get("completion"),s:14pt,f:zh-sans);v(13pt)
  }
  cut()
  {
    set page(footer-descent:26%,footer:folio("I"))
    counter(page).update(1)
    let abs(c,lang,keys)={
      let en=lang=="en"
      set par(first-line-indent:0pt,justify:false)
      set text(font:if en{latin-serif}else{zh-serif})
      for (k,vv) in (if en{
        (([Title: ],get("english_title")),([Discipline: ],get("english_discipline")),([Candidate: ],pv("english_names")),([Supervisor: ],pv("english_supervisor")))
      }else{(([论文题目：],meta.title),([学科专业：],get("discipline")),([学位申请人：],names.join("、")),([指导教师：],pv("supervisor")))}) {
        block(width:100%,above:0pt,below:1.6pt,{set par(leading:1.6pt,spacing:1.6pt);text(size:14pt,weight:"bold",top-edge:14pt,bottom-edge:0pt,k + if vv == "" or vv == none {[]} else {str(vv)})})
      }
      v(10pt);ct(if en{[ABSTRACT]}else{[摘　要]},f:if en{latin-serif}else{zh-serif});v(20pt);c
      if keys.len()>0{v(20pt);text(size:14pt,weight:"bold",if en{[Key words: ]}else{[关键词：]});keys.join(if en{"; "}else{"；"});parbreak()}
      let typ=if en{get("research_type_en")}else{get("research_type")}
      if typ != "" {parbreak();v(10pt);text(size:14pt,weight:"bold",if en{[Thesis category: ]}else{[论文类型：]});typ}
    }
    if use("abstract") != []{abs(use("abstract"),"zh",meta.keywords_list);cut()}
    if use("abstract-en") != []{abs(use("abstract-en"),"en",meta.keywords_en_list);cut()}
    ct([目　录]);v(20pt)
    {
      set par(first-line-indent:0pt)
      show outline.entry: e=>context{
        let at=e.element.location()
        let l=e.level
        let offset=if l==1{0pt}else if l==2{24pt}else{36pt}
        let p=counter(page).at(at).first()
        block(width:100%,above:0pt,below:4pt,{
          pad(left:offset,link(at,[#text(size:if l==1{14pt}else{12pt},weight:if l==1{"bold"}else{"regular"},e.prefix()+h(.4em)+e.element.body)#h(.5em)#box(width:1fr,repeat([.],gap:1pt))#h(.5em)#str(p)]))
        })
      }
      outline(title:none,depth:3)
    }
    if use("symbols") != []{cut();ct([符号表]);v(20pt);use("symbols")}
  }
  cut()
  let header=context {
    let n=here().page()
    let hds=query(<haust-header>).filter(x=>x.location().page() <= n)
    if hds.len()>0 {
      let cur=hds.last()
      align(center,text(size:10.5pt,if calc.even(n - cur.location().page()){cur.value}else{[河南科技大学硕士学位论文]}))
    }
  }
  set page(header-ascent:12%,header:header,footer-descent:26%,footer:folio("1"))
  counter(page).update(1)
  counter(heading).update(0)
  set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[第#n.first()章]}else{numbering("1.1",..n)}})
  let titleline(c,l:1) = block(width:100%,above:if l == 3{20pt}else{10pt},below:if l == 1{20pt}else if l == 2{10pt}else{0pt},
    sticky:true,align(if l == 1{center}else{left},text(font:zh-serif,size:if l == 1{16pt}else if l == 2{14pt}else{12pt},weight:"bold",c)))
  show heading: e=>context{
    let chapter=e.level==1
    let n=if e.numbering == none{[]}else{[#numbering(e.numbering,..counter(heading).at(e.location()))#h(1em)]}
    if chapter {
      cut()
      [#metadata(n+e.body)<haust-header>]
      if e.numbering != none{
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      }
    }
    titleline(n+e.body,l:e.level)
  }
  let cap(n)=numbering("1-1",calc.max(counter(heading).get().at(0,default:1),1),n)
  set math.equation(numbering:n=>[（#cap(n)）],number-align:right+horizon)
  set figure(gap:6pt)
  set figure.caption(separator:h(1em))
  show figure.where(kind:image):set block(above:20pt,below:20pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:cap)
  show figure.where(kind:table):set figure(supplement:[表],numbering:cap)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt)
  show table:set text(size:10.5pt)
  slots.body
  let back(c)=heading(level:1,numbering:none,outlined:true,c)
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {back([参考文献]);render-bib(slots.bibliography,size:10.5pt,leading:9.5pt,entry-spacing:9.5pt)}
  if use("appendix") != [] {
    back([附录])
    {
      set heading(numbering:none,outlined:false)
      show heading: e=>titleline(e.body,l:2)
      use("appendix")
    }
  }
  if use("glossary") != [] {back([缩略语词汇表]);use("glossary")}
  if not b and use("acknowledgements") != [] {back([致谢]);use("acknowledgements")}
  if not b and use("publications") != [] {back([攻读学位期间取得的研究成果]);use("publications")}
}
