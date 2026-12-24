#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind = meta.is_blind
  let value(k) = meta.at(k, default: "")
  let private(k) = if blind { "" } else { value(k) }
  let names = if blind { () } else { meta.authors.map(a => a.name) }
  let en-title = value("source_title")
  let translation = slots.at("translation", default: [])
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: (x: 2.8cm, top: 2.8cm, bottom: 3cm), footer: none)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3.6pt, spacing: 3.6pt, justify: true, first-line-indent: (amount: 2em, all: true))
  let center-title(s, n, f, weight:"regular") = block(width:100%, above:0pt, below:0pt, sticky:true,
    align(center, text(font:f, size:n, weight:weight, s)))
  {
    set page(margin:0pt)
    set par(first-line-indent:0pt, justify:false)
    v(182pt)
    align(center, image("hpu-wordmark.png",width:261.2pt,height:56.8pt,fit:"stretch"))
    v(10pt)
    center-title([本科毕业设计（论文）],30pt,zh-sans,weight:"bold")
    v(33pt)
    center-title([英文文献翻译],20pt,zh-fangsong)
    v(39pt)
    let cover-title(label, val, font) = {
      grid(columns:(72pt,296pt), align:top+left,
        pad(top:10pt, text(size:16pt,label)),
        block(width:296pt,breakable:false,layout(_=>{
          set par(leading:18pt, spacing:18pt)
          set text(font:font, size:18pt)
          let words=block(width:296pt,above:0pt,below:0pt,align(center,val))
          let lines=calc.max(2,calc.ceil(measure(words,width:296pt).height.pt()/36))
          block(width:296pt,height:calc.max(64pt,(lines - 1)*36pt + 24pt),{
            for j in range(lines) { place(top+left,dy:24pt+j*36pt,line(length:296pt,stroke:.6pt)) }
            words
          })
        })),
      )
    }
    pad(left:111.5pt,{
      cover-title([英文题目],en-title,latin-serif)
      v(19pt)
      cover-title([中文题目],meta.title,zh-serif)
    })
    v(24pt)
    pad(left:160pt,{
      let row(k,v) = grid(columns:(63.2pt,175pt),align:horizon,
        text(font:zh-fangsong,size:14pt,k),
        block(width:100%,above:0pt,below:0pt,inset:(bottom:1pt),
          stroke:(bottom:.5pt),align(center,text(font:zh-fangsong,size:14pt,if v == "" {h(1em)}else{v}))),
      )
      for (k,vv) in (([学院名称],private("college")),([专业名称],private("major")),([年级班级],private("cohort")),([学生姓名],names.join("、")),([指导教师],private("supervisor"))) {
        row(k,vv)
        v(10.5pt)
      }
    })
    v(28pt)
    center-title(if value("submission_month")==""{[年　　月]}else{value("submission_month")},16pt,zh-fangsong)
  }
  pagebreak(weak:true)
  {
    set par(first-line-indent:0pt)
    center-title([目　录],15pt,zh-sans,weight:"bold")
    v(15pt)
    outline(title:none,depth:3,indent:1.4em)
  }
  pagebreak(weak:true)
  set page(footer:context align(center,text(size:9pt,counter(page).display("1"))))
  counter(page).update(1)
  set heading(numbering:(..x)=>{let a=x.pos();if a.len()==1{numbering("1.",..a)}else{numbering("1.1",..a)}})
  show heading: it => context {
    let level=it.level
    let enrolled = it.numbering!=none
    let n=if enrolled{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.7em)]}else{[]}
    if level==1 and enrolled{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    block(width:100%, above:if level==1{14pt}else{8pt}, below:if level==1{12pt}else{6pt},sticky:true,{
      set par(first-line-indent:0pt,leading:if level==1{15pt}else if level==2{7pt}else{3.6pt})
      align(if level==1{center}else{left},
        text(font:if level==1{zh-strong}else{zh-serif}, size:if level==1{15pt}else if level==2{14pt}else{12pt},weight:if level<=2{"bold"}else{"regular"},n+it.body))
    })
  }
  let cap(n)=numbering("1-1",calc.max(1,counter(heading).get().at(0,default:1)),n)
  show figure.where(kind:image):set figure(supplement:[图],numbering:cap)
  show figure.where(kind:image):set block(above:15.6pt,below:15.6pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:cap)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt, weight:"regular")
  set figure.caption(separator:h(.7em))
  show table:set text(size:10.5pt)
  show footnote.entry:set text(size:10.5pt)
  set math.equation(numbering:n=>[(#cap(n))],number-align:right+horizon)
  let part(title, content) = {
    heading(level:1,numbering:none,outlined:true,title)
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    content
  }
  part(if en-title==""{[外文资料]}else{text(font:latin-serif,en-title)},slots.body)
  if translation != [] {
    pagebreak(weak:true)
    part(meta.title,translation)
  }
  if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
    heading(level:1,numbering:none,outlined:true)[参考文献]
    render-bib(slots.bibliography,size:10.5pt,leading:3pt,entry-spacing:3pt)
  }
}
