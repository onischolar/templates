#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let blind=m("is_blind")==true
  let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
  let title=m("title")
  let margins=(left:27.5mm,right:17.5mm,top:25.4mm,bottom:25.4mm)
  let lead=6pt
  let br()=pagebreak(weak:true)
  let clear(b)={set par(first-line-indent:0pt,justify:false);b}
  let mid(b)=align(center,clear(b))
  let txt(b,size:12pt,font:zh-serif,weight:"regular")=text(b,font:latin-serif+font,size:size,weight:weight)
  let sans(b,size:16pt,weight:"regular")=text(b,font:zh-sans,size:size,weight:weight)
  let header-label=[安阳学院毕业论文（设计）]
  let page-head=place(top,dy:57pt,block(width:100%)[#mid(txt(header-label,size:9pt))#place(top+left,dy:12pt,line(length:100%,stroke:.5pt))#place(top+left,dy:13pt,line(length:100%,stroke:.5pt))])
  set document(title:title,author:names)
  set text(font:latin-serif+zh-serif,size:12pt,lang:"zh",top-edge:.9em,bottom-edge:-.1em)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:2em,all:true),justify:false)
  set page(paper:"a4",margin:margins,header:none,footer:none)
  show raw.where(block:true):oni-raw-block
  let ct=[毕业论文（设计）诚信承诺书]
  if not blind{
    page[
      #place(top+left,dx:127pt,dy:9pt,image("ayxy-cover-emblem.jpg",width:68.55pt,height:48.20pt,fit:"stretch"))
      #v(19pt)
      #pad(left:38pt)[#mid(text([安阳学院],font:zh-kai,size:26pt))]
      #pad(left:38pt)[#mid(text([ANYANG UNIVERSITY],font:latin-serif,size:12pt))]
      #v(67pt)
      #mid(txt([毕业论文（设计）],size:36pt,weight:"bold"))
      #v(78pt)
      #pad(left:74pt,right:72pt)[#grid(columns:(56pt,1fr),align:(left+horizon,center+horizon),sans([题　目：]),block(width:100%,stroke:(bottom:.45pt),mid(sans(title,weight:"bold"))))]
      #v(4fr)
      #let field(l,x)=grid(columns:(83pt,1fr),align:(right+horizon,center+horizon),
        sans([#l：],size:14pt),block(width:100%,inset:(bottom:3pt),stroke:(bottom:.5pt),mid(sans(x,size:14pt))))
      #pad(left:43pt,right:183pt)[
        #for (l,x) in (([二级学院],[继续教育学院]),([专　　业],m("major")),([班　　级],m("cohort")),([学　　号],str(m("student_id"))),([姓　　名],names.join("、")),([指导教师],m("supervisor"))){
          field(l,x)
          v(21pt)
        }
      ]
      #v(1fr)
      #mid(txt(if has(m("completion_date")){m("completion_date")}else{[　　年　月　日]},size:14pt,weight:"bold"))
    ]
    page[
      #v(13pt)
      #mid(sans(ct,weight:"bold"))
    ]
    page(margin:(left:26.8mm,right:16mm,top:36mm,bottom:15mm),header:page-head,header-ascent:0pt)[
      #block(width:100%,height:709pt,stroke:.6pt,breakable:false)[
      #table(columns:(26%,24%,13%,37%),align:(center+horizon,left+horizon,center+horizon,left+horizon),stroke:.6pt,inset:6pt,
        table.cell(colspan:2,align:left+horizon)[毕业论文（设计）题目],table.cell(colspan:2,align:center+horizon,title),
        [二级学院],[继续教育学院],[专业],m("major"),
        [学生姓名],names.join("、"),[班级],m("cohort"),
        [指导教师姓名],table.cell(colspan:3,m("supervisor")))
      #pad(x:2pt)[
      #set par(leading:16pt,spacing:16pt)
      #v(24pt)
      #clear([本人慎重承诺和声明：])
      #v(12pt)
      1. 我承诺在毕业论文（设计）完成过程中遵守学校有关规定，恪守学术规范。此毕业论文（设计）中均系本人在指导教师指导下独立完成，没有剽窃、抄袭他人的学术观点、思想和成果，没有篡改研究数据，凡涉及其他作者的观点和材料，均作了注释。如有违规行为发生，我愿承担一切责任，接受学校的处理，并承担相应的法律责任。
      #v(27pt)
      #clear([学生签字：　　　　　　　年　月　日])
      #v(23pt)
      2. 学校有权保留并向上级有关部门送交本毕业论文（设计）全套材料电子版和纸质版，以及公布全部或部分毕业论文（设计）内容。
      #v(22pt)
      #clear([备注：#m("declaration_notes")])
      #v(27pt)
      #clear([学生签字：　　　　　　　　　指导教师签字：])
      #v(57pt)
      #clear([　　　　　　　　　　年　月　日])
      #v(20pt)
      #clear(txt([说明：学生毕业论文（设计）如有保密等要求，请在备注中注明，承诺内容第 2 条即以备注为准。],size:10.5pt))
      ]
      ]
    ]
  }
  let fm=<ayxy-humanities-prelims>
  let bm=<ayxy-humanities-main>
  let folio(p)={
    let f=query(fm).first().location().page()
    let b=query(bm).first().location().page()
    if p>=b{str(p - b + 1)}else if p>=f{numbering("I",p - f + 1)}else{""}
  }
  set page(
    header:page-head,
    header-ascent:0pt,footer-descent:0pt,
    footer:place(bottom,dy:-37pt,context block(width:100%,mid(txt(folio(here().page()),size:10.5pt)))))
  [#metadata(none)<ayxy-humanities-prelims>]
  let majorhead(x)=block(width:100%,above:0pt,below:24pt,sticky:true,mid(sans(x)))
  if has(s("abstract")){
    v(24pt)
    majorhead([摘　要])
    {set par(justify:false);s("abstract")}
    if has(m("keywords")){
      v(18pt)
      clear([#sans([关键词：],size:12pt)#m("keywords").replace(regex("[,，;；]\\s*"),"；")])
    }
    br()
  }
  if has(s("abstract-en")){
    v(24pt)
    block(width:100%,above:0pt,below:24pt,sticky:true,mid(txt([ABSTRACT],size:16pt)))
    {set text(font:latin-serif);set par(justify:true);s("abstract-en")}
    if has(m("keywords_en")){
      v(18pt)
      let words=m("keywords_en").split(regex("[,，;；]\\s*")).filter(x=>x!="")
      words=words.map(x=>upper(x.first())+x.slice(x.first().len()))
      clear([#txt([Keywords: ],weight:"bold")#words.join("; ")])
    }
    br()
  }
  let nfmt(..num)={
    let n=num.pos()
    if n.len()==1{[#numbering("一",n.first())、]}
    else if n.len()==2{[（#numbering("一",n.last())）]}
    else if n.len()==3{numbering("1.",n.last())}
    else if n.len()==4{numbering("①.",n.last())}
    else{numbering("a.",n.last())}
  }
  let label-body(it)=if it.body.func()==text{it.body.text.replace(regex("\\s+"),"")}else{""}
  let special(it)=it.level==1 and label-body(it) in ("前言","引言","结语")
  let hp(it)=if it.numbering==none or special(it){[]}else{context{
    let n=counter(heading).at(it.location())
    if n.len()==1{
      let earlier=query(heading.where(level:1)).filter(h=>h.numbering!=none)
      let idx=earlier.position(h=>h.location()==it.location())
      if idx!=none{n.at(0)=calc.max(1,n.first() - earlier.slice(0,idx).filter(special).len())}
    }
    let v=numbering(nfmt,..n)
    if n.len()<=2{v}else{txt(v)+h(.5em)}
  }}
  if m("toc",d:true)!=false{
    v(24pt)
    majorhead([目　录])
    {
      show outline.entry:it=>context{
        let hd=it.element
        let dest=hd.location()
        let label=hp(hd)
        block(width:100%,above:0pt,below:6pt,clear(link(dest,[
          #h((hd.level - 1)*28pt)
          #(if hd.level==1{sans([#label#hd.body],size:14pt)}else{txt([#label#hd.body],size:14pt)})
          #h(3pt)#box(width:1fr,repeat([.],gap:1pt))#h(3pt)#txt(folio(dest.page()),size:14pt)
        ])))
      }
      outline(title:none,depth:3)
    }
    br()
  }
  [#metadata(none)<ayxy-humanities-main>]
  v(24pt)
  set heading(numbering:nfmt)
  show heading:it=>{
    if it.level==1 and it.numbering!=none and not special(it) {counter(math.equation).update(0)}
    let h=[#hp(it)#it.body]
    let tier=it.level
    block(width:100%,sticky:true,
      above:if tier==1{24pt}else if tier==2{10.5pt}else{9pt},
      below:if tier==1{if it.numbering==none or special(it){24pt}else{12pt}}else if tier==2{10.5pt}else{9pt},
      if tier==1 and (it.numbering==none or special(it)){mid(sans(h))}
      else if tier==2{{set par(first-line-indent:-7pt,justify:false);sans(h,size:14pt)}}
      else{clear(sans(h,size:if tier==1{16pt}else{12pt}))})
  }
  show figure:set align(center)
  show figure.where(kind:table):set figure(numbering:"1",supplement:[表])
  show figure.where(kind:image):set figure(numbering:"1",supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-kai,size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set table(stroke:(x,y)=>(top:if y==0{1pt}else{none},bottom:if y==0{.6pt}else{none}),align:center+horizon)
  show table:t=>block(breakable:true,stroke:(bottom:1pt),t)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  set math.equation(numbering:n=>{
    let h=counter(heading).get()
    let earlier=query(heading.where(level:1)).filter(h=>h.numbering!=none)
    let idx=if h.len()>0{calc.max(0,h.first() - 1)}else{0}
    numbering("(1-1)",if h.len()>0{calc.max(1,h.first() - earlier.slice(0,calc.min(idx,earlier.len())).filter(special).len())}else{1},n)
  },number-align:right+horizon)
  s("body")
  let part(name,body)={br();heading(numbering:none,name);body}
  if has(s("bibliography")){part([参考文献],render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead))}
  if has(s("appendix")){
    part([附　录],{
      let ap=counter("ayxy-appendix")
      show heading.where(level:1):it=>{ap.step();counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);block(width:100%,sticky:true,mid(sans(context [附录 #numbering("A",calc.max(ap.get().first(),1))　#it.body],size:14pt)))}
      set heading(outlined:false,numbering:none)
      show figure.where(kind:image):set figure(numbering:n=>numbering("A1",calc.max(ap.get().first(),1),n))
      show figure.where(kind:table):set figure(numbering:n=>numbering("A1",calc.max(ap.get().first(),1),n))
      set math.equation(numbering:n=>numbering("(A1)",calc.max(ap.get().first(),1),n))
      s("appendix")
    })
  }
  if not blind and has(s("acknowledgements")){part([致　谢],s("acknowledgements"))}
  if not blind{
    br()
    page(header:none,footer:none)[
      #set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      #v(25pt)
      #mid(txt([独创性声明],size:18pt,weight:"bold"))
      #v(30pt)
      本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不含任何其他个人或集体已经发表或撰写过的研究成果，也不包含为获得安阳学院或其他教育机构的学位或证书而使用过的材料。对本文的研究做出重要贡献的个人和集体，均已在论文中作了明确的说明并表示了谢意。本人完全意识到本声明的法律结果由本人承担。
      #v(36pt)
      #clear([学位论文作者签名：　　　　　　　　签字日期：　　年　月　日])
      #v(64pt)
      #mid(txt([学位论文版权使用授权书],size:18pt,weight:"bold"))
      #v(28pt)
      本学位论文作者完全了解安阳学院有关保留、使用学位论文的规定。特授权安阳学院可以将学位论文的全部或部分内容编入有关数据库进行检索，并采用影印、缩印或扫描等复制手段保存、汇编以供查阅和借阅。同意学校向国家有关部门或机构送交论文的复印件和电子文档。
      #parbreak()
      （保密的学位论文在解密后适用本授权说明）
      #v(37pt)
      #clear([学位论文作者签名：　　　　　　　　签字日期：　　年　月　日])
      #v(42pt)
      #clear([导师签名：　　　　　　　　　　　　签字日期：　　年　月　日])
    ]
  }
}
