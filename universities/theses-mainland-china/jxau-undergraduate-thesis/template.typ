#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)={let value=meta.at(k,default:"");if value==none{""}else{value}}
  let s(k)=slots.at(k,default:none)
  let p(k)=s(k) not in (none,[],[ ])
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name).filter(v=>v!=none and v!="")}
  let nodes(c)=if c.has("children"){c.children}else{(c,)}
  set document(title:m("title"),author:names)
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:28mm,right:25mm),numbering:none)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:10pt,spacing:10pt)
  let center-title(t,fs:14pt,face:zh-sans)=block(width:100%,above:22pt,below:22pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:22pt-fs,spacing:22pt-fs)
    align(center,text(t,font:face,size:fs,weight:"bold"))
  })
  if not meta.is_blind{
    align(center,{
      v(14mm)
      image("assets/wordmark.jpg",width:80mm,alt:"江西农业大学")
      v(8pt)
      text([JIANGXI AGRICULTURAL UNIVERSITY],font:latin-serif,size:12pt)
      v(10mm)
      text([本 科 毕 业 论 文（设 计）],font:zh-sans,size:24pt)
      v(15mm)
      image("assets/logo.jpg",width:33mm,alt:"江西农业大学校徽")
      v(12mm)
      grid(columns:(20mm,1fr),align:(left+top,center+top),[题目：],block(width:100%,stroke:(bottom:.6pt),inset:(bottom:3pt),align(center,text(m("title"),font:zh-sans,size:16pt))))
      v(1fr)
      block(width:125mm,{
        set text(font:zh-serif,size:18pt,weight:"bold")
        set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
        let fields=(("学　院",m("department")),("姓　名",names.join("、")),("学　号",m("student_id")),("专　业",m("major")),("班　级",m("class_name")),("指导教师",m("supervisor")),("职　称",m("supervisor_title")))
        grid(columns:(37mm,1fr),align:(right+top,left+top),row-gutter:7pt,..fields.map(((k,v))=>([#k：],block(width:100%,stroke:(bottom:.6pt),inset:(bottom:2pt),if v==none or v==""{box(height:18pt)}else{str(v)}))).flatten())
      })
      v(1fr)
      if m("date")!=""{text(m("date"),font:zh-serif,size:18pt,weight:"bold")}
      v(15mm)
    })
    pagebreak(weak:true)
  }
  if nodes(slots.body).any(c=>c.func()==heading) or p("abstract") or p("abstract-en"){
    center-title([目　录],fs:16pt)
    {set par(first-line-indent:0pt,justify:false);outline(title:none,depth:3,indent:1em)}
    pagebreak(weak:true)
  }
  set page(numbering:"I",number-align:center+bottom)
  counter(page).update(1)
  if p("abstract"){
    {show heading:h=>center-title([摘要]);heading([中文摘要],numbering:none)}
    s("abstract")
    if meta.keywords_list.len()>0{v(22pt);[#text([关键词：],font:zh-sans,size:14pt,weight:"bold")#meta.keywords_list.join("；")]}
    pagebreak(weak:true)
  }
  if p("abstract-en"){
    {show heading:h=>center-title([Abstract],face:latin-serif);heading([英文摘要],numbering:none)}
    {set text(font:latin-serif);s("abstract-en");if meta.at("keywords_en_list",default:()).len()>0{v(22pt);[#strong[Key words: ]#meta.keywords_en_list.join("; ")]}}
    pagebreak(weak:true)
  }
  set page(numbering:"1",number-align:center+bottom)
  counter(page).update(1)
  set heading(numbering:"1.1.1")
  show heading:h=>{
    let fs=if h.level==1{14pt}else{12pt}
    let face=if h.level<=2{zh-sans}else{zh-serif}
    set text(font:face,size:fs,weight:if h.level<=2{"bold"}else{"regular"})
    set par(first-line-indent:0pt,justify:false,leading:22pt-fs,spacing:22pt-fs)
    block(width:100%,above:if h.level==1 or h.level>=4{22pt}else{11pt},below:if h.level==1 or h.level>=4{22pt}else{11pt},sticky:true,if h.numbering==none{align(center,h)}else{align(left,h)})
  }
  set figure(numbering:"1",gap:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  slots.body
  if p("notes"){pagebreak(weak:true);heading([注释],numbering:none);s("notes")}
  if p("bibliography") or p("bib_manual"){
    pagebreak(weak:true);heading([参考文献],numbering:none)
    {set text(size:10.5pt);set par(first-line-indent:0pt,leading:11.5pt,spacing:11.5pt)
    if slots.bib_entries.len()>0{if p("bib_manual"){s("bib_manual")};oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:11.5pt,entry-spacing:11.5pt)}else if p("bibliography"){render-bib(s("bibliography"),size:10.5pt,leading:11.5pt,entry-spacing:11.5pt)}else{s("bib_manual")}}
  }
  if p("appendix"){
    pagebreak(weak:true);heading([附录],numbering:none)
    counter(heading).update(0)
    set heading(numbering:"A.1")
    s("appendix")
  }
  if p("acknowledgements") and not meta.is_blind{pagebreak(weak:true);heading([致谢],numbering:none);s("acknowledgements")}
}
