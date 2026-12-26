#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let en=meta.lang_code=="en"
  let font=if en{latin-serif}else{zh-kai}
  let body-size=if en{12pt}else{14pt}
  let leading=if en{3pt}else{13pt}
  let doctor=m("degree")=="doctor"
  let title=m("title")
  let zh-title=if en{m("title_zh")}else{title}
  let en-title=if en{title}else{m("title_en")}
  let candidate=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let private(k)=if meta.is_blind{""}else{m(k)}
  let sheet=(paper:"a4",margin:(top:25mm,bottom:25mm,left:38mm,right:25mm))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=slots.body
  let chunks=seq(body)
  let work=body not in (none,[],[ ])
  let chaptered=chunks.any(x=>x.func()==heading)
  let centerline(body,size:body-size,face:font,weight:"bold")=block(width:100%,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(center,text(font:face,size:size,weight:weight,body))
  })
  let header= context block(width:100%,{
    set text(font:font,size:10pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:0pt,justify:false)
    let heads=query(heading).filter(h=>h.level<=2 and h.location().page()<=here().page())
    let same=heads.filter(h=>h.location().page()==here().page())
    let current=same.first(default:heads.last(default:none))
    let title-width=measure(text(size:10pt,font:font,title)).width
    let half=(210mm-38mm-25mm)/2-4mm
    grid(columns:(1fr,1fr),column-gutter:8pt,align:left+top,
      if title-width<=half{title}else{[]},
      if current!=none{align(right,current.body)}else{[]},
    )
    v(3pt)
    line(length:100%,stroke:1pt)
  })
  set document(title:title,author:if candidate==""{()}else{(candidate,)})
  set text(font:font,size:body-size,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:leading,spacing:if en{5pt}else{18pt})
  page(paper:"a4",margin:(top:25mm,bottom:25mm,left:40mm,right:28mm),numbering:none,header:none,footer:none,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    v(35mm)
    if zh-title!=""{
      set text(font:zh-kai,size:22pt)
      grid(columns:(auto,1fr),column-gutter:3pt,align:left+top,[題目：],zh-title)
    }
    if en-title!=""{
      v(9mm)
      set text(font:latin-serif,size:18pt)
      grid(columns:(auto,1fr),column-gutter:3pt,align:left+top,[Title:],en-title)
    }
    v(1fr)
    align(center, block(width:104mm,{
      set text(font:zh-kai,size:14pt)
      let label(zh,eng)=block(width:100%,{
        zh
        linebreak()
        text(font:latin-serif,eng)
      })
      let value(v)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt,x:3pt),align(center,v))
      grid(columns:(28mm,7mm,1fr),row-gutter:6pt,column-gutter:2pt,align:left+horizon,
        label([姓　名],[Name]),[：],value(candidate),
        label([學　號],[Student No.]),[：],value(private("student_id")),
        label([學　院],[Faculty]),[：],value(m("faculty")),
        label([課　程],[Program]),[：],value(if m("program")!=""{m("program")}else{if doctor{"博士學位課程"}else{"碩士學位課程"}}),
        label([專　業],[Major]),[：],value(m("major")),
        label([指導老師],[Supervisor]),[：],value(private("supervisor")),
        label([日　期],[Date]),[：],value(m("date")),
      )
    }))
    v(28mm)
  })
  if has("abstract") or has("abstract-en") or chaptered or has("symbols"){
    set page(..sheet,header:header,header-ascent:9mm,numbering:"I",number-align:center+bottom,footer-descent:8mm)
    counter(page).update(2)
    let front(t,face:font,size:if en{18pt}else{22pt},listed:true)={
      show heading:it=>centerline(it.body,size:size,face:face)
      heading(t,numbering:none,outlined:listed)
      v(if en{15pt}else{21pt})
    }
    if has("abstract"){
      front([摘要],face:zh-kai,size:22pt)
      {
        set text(font:zh-kai,size:14pt)
        set par(first-line-indent:(amount:2em,all:true),leading:13pt,spacing:18pt)
        s("abstract")
        if meta.keywords_list.len()>0{
          parbreak()
          [關鍵詞：#meta.keywords_list.join("；")]
        }
      }
      pagebreak(weak:true)
    }
    if has("abstract-en"){
      front([Abstract],face:latin-serif,size:18pt)
      {
        set text(font:latin-serif,size:12pt)
        set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:5pt)
        s("abstract-en")
        if meta.keywords_en_list.len()>0{
          parbreak()
          [Keywords: #meta.keywords_en_list.join("; ")]
        }
      }
      pagebreak(weak:true)
    }
    if chaptered{
      front(if en{[Table of Contents]}else{[目錄]},listed:false)
      show outline.entry:e=>{
        set text(font:font,size:body-size,weight:"regular")
        set par(first-line-indent:0pt,leading:if en{3pt}else{6pt},spacing:5pt)
        block(width:100%,above:if e.level==1{8pt}else{0pt},below:3pt,e)
      }
      outline(title:none,depth:2,indent:2em)
      pagebreak(weak:true)
    }
    if has("symbols"){
      front(if en{[List of Symbols]}else{[符號說明]})
      s("symbols")
      pagebreak(weak:true)
    }
  }
  if work or has("bibliography") or has("appendix") or has("acknowledgements") or has("biography") or has("publications"){
    set page(..sheet,header:header,header-ascent:9mm,numbering:"1",number-align:center+bottom,footer-descent:8mm)
    counter(page).update(1)
    let hn(..ns)={
      let n=ns.pos()
      if en {
        if n.len()==1{[Chapter #n.first()]}else{numbering("1.1",..n)}
      }else if n.len()==1{[第#numbering("一",n.last())章]}
      else if n.len()==2{[第#numbering("一",n.last())節]}
      else if n.len()==3{numbering("一、",n.last())}
      else if n.len()==4{numbering("（一）",n.last())}
      else if n.len()==5{numbering("1.",n.last())}
      else{numbering("(1)",n.last())}
    }
    set heading(numbering:hn)
    show heading:set text(font:font,size:body-size,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:5pt,spacing:0pt)
    show heading:set block(width:100%,above:14pt,below:12pt,sticky:true)
    show heading.where(level:1):set text(size:if en{18pt}else{22pt})
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set block(above:16pt,below:18pt)
    show heading.where(level:2):set text(size:if en{16pt}else{18pt})
    show heading.where(level:2):set align(center)
    show heading.where(level:3):set text(size:if en{14pt}else{16pt},style:"italic")
    let num(n)=numbering("1-1",calc.max(1,counter(heading).get().first()),n)
    let eqnum(n)=numbering("1.1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]},numbering:num,gap:6pt)
    show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]},numbering:num,gap:6pt)
    show figure:set block(above:8pt,below:8pt)
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(font:font,size:if en{12pt}else{14pt})
    show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,it))
    show figure.where(kind:table):set figure.caption(position:top)
    set table(inset:4pt,align:left+top)
    show table.cell:set text(size:12pt)
    show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    set math.equation(numbering:n=>[(#eqnum(n))],number-align:right)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    let reset()={
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    let first=true
    for x in chunks{
      if x.func()==heading and x.at("depth",default:1)==1{
        if not first{pagebreak(weak:true)}
        first=false
        reset()
      }
      x
    }
    let endhead(t)={
      pagebreak(weak:true)
      heading(t,numbering:none,outlined:true)
    }
    if has("bibliography"){
      endhead(if en{[References]}else{[參考文獻]})
      render-bib(slots.bibliography,size:body-size,leading:leading,entry-spacing:leading)
    }
    if has("appendix"){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let n=ns.pos()
        if n.len()==1{
          if en{[Appendix #numbering("A",n.first())]}else{[附錄 #numbering("A",n.first())]}
        }else{numbering("A.1",..n)}
      })
      let appnum(n)=numbering("A-1",calc.max(1,counter(heading).get().first()),n)
      show figure.where(kind:image):set figure(numbering:appnum)
      show figure.where(kind:table):set figure(numbering:appnum)
      set math.equation(numbering:n=>[(#appnum(n))])
      let ap=seq(s("appendix"))
      let first=true
      reset()
      if not ap.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(if en{[Appendix]}else{[附錄]},numbering:none,outlined:true)}
      for x in ap{
        if x.func()==heading and x.at("depth",default:1)==1{
          if not first{pagebreak(weak:true)}
          first=false
          reset()
        }
        x
      }
    }
    if not meta.is_blind and has("acknowledgements"){
      endhead(if en{[Acknowledgements]}else{[致謝]})
      s("acknowledgements")
    }
    if not meta.is_blind and has("biography"){
      endhead(if en{[Curriculum Vitae]}else{[個人簡歷]})
      s("biography")
    }
    if not meta.is_blind and has("publications"){
      endhead(if en{[Publications]}else{[本人發表的論文和著作]})
      s("publications")
    }
  }
}
