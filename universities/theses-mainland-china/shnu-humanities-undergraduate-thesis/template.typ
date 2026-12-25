#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "") = meta.at(k, default:d)
  let blind = meta.is_blind
  let p(k) = if blind {""} else {g(k)}
  let names = if blind {()} else {meta.authors.map(a=>a.name)}
  let sheet = (paper:"a4",margin:(x:31.7mm,y:25.4mm),numbering:none,header:none)
  let center-title(x,n:16pt,f:zh-sans) = align(center,block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    text(x,size:n,font:f,weight:"bold")
  }))
  set document(title:meta.title,author:names)
  set text(size:12pt,font:latin-serif+zh-serif,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  page(..sheet,footer:none,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    v(13mm); center-title([本 科 毕 业 论 文（设 计）],n:26pt)
    v(17mm)
    let fields = (([题目（中文）：],meta.title),([（英文）：],g("title_en")),
      ([学　　院],p("school")),([年级专业],g("major")),([学生姓名],names.join("、")),
      ([学　　号],p("student_id")),([指导教师],p("supervisor")))
    align(center,grid(columns:(35mm,99mm),row-gutter:14pt,align:(right+horizon,left+horizon),
      ..fields.enumerate().map(((i,(key,value))) => (
        text(key,size:14pt),block(width:100%,stroke:(bottom:.45pt),inset:(bottom:4pt),
          align(center,text(value,size:if i==0{15pt}else{14pt},font:if i==0{zh-sans}else{latin-serif+zh-serif},weight:if i==0{"bold"}else{"regular"})))
      )).flatten()))
    v(1fr)
    align(center,text([完成日期　#p("date")],size:14pt)); v(14mm)
  })
  let start(l) = query(<shnu-hum-body>).any(x=>x.location().page()<=l.page())
  let folio(l) = {
    let n=counter(page).at(l).first()
    if start(l){str(n)}else{numbering("I",n)}
  }
  set page(..sheet,footer:context align(center,text(folio(here()),font:latin-serif,size:9pt)),footer-descent:4mm)
  counter(page).update(1)
  if not blind and p("declaration_pdf") != "" {
    let count = int(g("declaration_pages",d:1))
    oni-embed-pdf-pages(p("declaration_pdf"),pages:range(1,count+1))
    counter(page).update(count+1)
  } else if not blind and "declaration" in slots {
    center-title([上海师范大学本科毕业论文（设计）])
    center-title([诚信声明])
    v(22pt); slots.declaration; pagebreak(weak:true)
  }
  let kw(title,values,face:zh-serif) = if values.len() > 0{
    block({
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      [#text(title,size:14pt,weight:"bold",font:if face==latin-serif{latin-serif}else{zh-sans})#text(values.join("；"),font:face)]
    })
  }
  if "abstract" in slots {
    center-title([摘要]);v(10pt);slots.abstract;kw([关键词：],meta.keywords_list)
  }
  if "abstract-en" in slots {
    if "abstract" in slots {v(15pt)}
    set text(font:latin-serif,lang:"en",size:14pt,top-edge:1em,bottom-edge:0pt)
    set par(leading:6pt,spacing:6pt,first-line-indent:(amount:2em,all:true))
    center-title([Abstract],n:14pt,f:latin-serif);v(10pt);slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,face:latin-serif)
  }
  if "abstract" in slots or "abstract-en" in slots {pagebreak(weak:true)}
  let num(..xs) = {
    let p=xs.pos(); let n=p.last()
    if p.len() == 1{[第#numbering("一",n)章]}else if p.len() == 2{numbering("一、",n)}
    else if p.len() == 3{numbering("（一）",n)}else if p.len() == 4{numbering("1.",n)}
    else{numbering("（1）",n)}
  }
  let pre(hd)=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(1em)]}
  set heading(numbering:num)
  show heading:hd=>context{
    let lv=hd.level
    let size=(16pt,15pt,14pt,12pt).at(lv - 1,default:12pt)
    let f=if lv < 5{zh-sans}else{zh-serif}
    let t=[#pre(hd)#hd.body]
    block(width:100%,above:if lv==1{14pt}else{7pt},below:if lv==1{9pt}else{5pt},sticky:true,
      if lv==1{center-title(t,n:size,f:f)}else{
        set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
        pad(left:if lv >= 3{8.5mm}else{0mm},text(t,size:size,font:f,weight:"bold"))
      })
  }
  if "abstract" in slots or "abstract-en" in slots {
    center-title([目　录]);v(14pt)
    context for hd in query(heading).filter(e=>e.outlined and e.level <= 3){
      block(link(hd.location(),pad(left:(hd.level - 1)*1em,{
        set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
        [#pre(hd)#hd.body#box(width:1fr,repeat[.])#folio(hd.location())]
      })))
    }
    pagebreak(weak:true)
  }
  counter(page).update(1);[#metadata(none)<shnu-hum-body>]
  counter(heading).update(0)
  set figure.caption(separator:[　])
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show footnote.entry:set text(size:9pt)
  let circ(i)=context{
    let notes=query(footnote)
    let n=notes.at(i - 1,default:none)
    let j=if n==none{1}else{notes.slice(0,i).filter(x=>x.location().page()==n.location().page()).len()}
    if j <= 20{numbering("①",j)}else{str(j)}
  }
  set footnote(numbering:circ)
  show quote.where(block:true): q=>block(inset:(x:2em),above:8pt,below:8pt,{
    set text(size:12pt,font:zh-fangsong)
    set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt)
    q.body
  })
  if "introduction" in slots {let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if not intro-titled{heading[绪论]};slots.introduction}
  slots.body
  if "conclusion" in slots {{
    let section-content = slots.conclusion
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading[结语] }; section-content
  }}
  if slots.bibliography not in (none,[]){
    heading(numbering:none)[参考文献]
    {set text(font:zh-fangsong);render-bib(slots.bibliography,size:10.5pt,leading:7.5pt,entry-spacing:7.5pt,hanging-indent:7.4mm)}
  }
  if "appendix" in slots {
    heading(numbering:none)[附录]
    {set heading(numbering:none);set text(font:zh-fangsong,size:10.5pt);set par(leading:7.5pt,spacing:7.5pt);slots.appendix}
  }
  if not blind and "acknowledgements" in slots {heading(numbering:none)[致谢];slots.acknowledgements}
}
