#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let en = m("body_language") == "en"
  let doc = m("degree") == "doctor"
  let report = m("work_type") == "report"
  let paper = m("edition") == "print"
  let degree = if doc {"博士"} else {"碩士"}
  let kind = if report {"專業實務報告"} else {"論文"}
  let enkind = if report {"Professional Practice Report"} else if doc {"Doctoral Dissertation"} else {"Master Thesis"}
  let title = m("title")
  let candidate = if meta.is_blind {""} else {meta.authors.map(a => a.name).first(default: "")}
  let private(k) = if meta.is_blind {""} else {m(k)}
  let face = if en {latin-serif} else {zh-kai}
  let sheet = (paper:"a4", margin:(top:3.2cm,bottom:2.5cm,left:3.8cm,right:2.5cm))
  let cover-sheet = (paper:"a4", margin:(top:4cm,bottom:3cm,left:3.8cm,right:2.5cm))
  set document(title:title, author:if candidate=="" {()} else {(candidate,)})
  set text(font:face,size:14pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt)
  let centerline(c,size:18pt,font:zh-kai) = block(width:100%,{
    set par(first-line-indent:0pt,leading:size/2,spacing:0pt,justify:false)
    align(center,text(size:size,font:font,c))
  })
  let cover() = {
    centerline([長庚大學#m("department")])
    centerline(degree+kind)
    centerline(m("department_en"),size:14pt,font:latin-serif)
    centerline([Chang Gung University],size:16pt,font:latin-serif)
    centerline(enkind,size:16pt,font:latin-serif)
    v(1fr)
    centerline(title)
    if m("title_en") != "" {
      v(9pt)
      centerline(m("title_en"),font:latin-serif)
    }
    v(1fr)
    centerline([研究生：#candidate])
    if private("author_en") != "" {
      centerline([Graduate Student: #private("author_en")],font:latin-serif)
    }
    v(1fr)
    centerline([指導教授：#private("supervisor")])
    if private("supervisor_en") != "" {
      centerline([Advisor: #private("supervisor_en")],font:latin-serif)
    }
    v(1fr)
    centerline([中華民國#m("date")])
    if m("date_en") != "" {
      centerline(m("date_en"),font:latin-serif)
    }
  }
  if paper {
    page(..cover-sheet,numbering:none,header:none,footer:none,cover())
  }
  page(..cover-sheet,numbering:none,header:none,footer:none,cover())
  let sig(label,name) = grid(columns:(4.5cm,1fr),column-gutter:8pt,align:left+bottom,
    label,block(width:100%,{text(size:12pt,name);v(18pt);line(length:100%,stroke:.5pt)}))
  if not meta.is_blind and (candidate!="" or has("recommendation")) {
    page(..sheet,numbering:none,header:none,footer:none,{
      if has("recommendation") {s("recommendation")} else {
        set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
        if en {
          centerline([Chang Gung University],size:24pt,font:latin-serif)
          centerline([Recommendation Letter from the #enkind Advisor],size:20pt,font:latin-serif)
        } else {
          centerline([長庚大學#degree 學位#kind],size:24pt)
          centerline([指導教授推薦書],size:22pt)
        }
        v(1fr)
        if en {
          [This #enkind is by #candidate of the graduate program in #m("department_en"), entitled:]
        } else {
          [#m("department")　#candidate 君所提之論文]
        }
        v(14pt)
        centerline(if en and m("title_en")!="" {m("title_en")} else {title},size:18pt,font:face)
        v(14pt)
        if en {
          [which is written under my supervision, and I agree to propose it for examination.]
        } else {
          [係由本人指導撰述，同意提付審查。]
        }
        v(1fr)
        sig(if en {[Advisor (Signature)]} else {[指導教授（簽名）]},if en and private("supervisor_en")!="" {private("supervisor_en")} else {private("supervisor")})
        v(24pt)
        centerline(if en {private("defense_date")} else {[中華民國#private("defense_date")]},size:16pt,font:face)
        v(1fr)
      }
    })
  }
  if not meta.is_blind and (candidate!="" or has("approval")) {
    page(..sheet,numbering:none,header:none,footer:none,{
      if has("approval") {s("approval")} else {
        set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
        if en {
          centerline([Chang Gung University],size:24pt,font:latin-serif)
          centerline([#enkind Oral Defense Committee Certification],size:20pt,font:latin-serif)
          v(15pt)
          [This #enkind is by #candidate of the graduate program in #m("department_en"), entitled:]
        } else {
          centerline([長庚大學#degree 學位#kind],size:22pt)
          centerline([口試委員會審定書],size:26pt)
          v(15pt)
          [#m("department")　#candidate 君所提之論文]
        }
        v(9pt)
        centerline(title,size:16pt)
        if m("title_en")!="" {centerline(m("title_en"),size:16pt,font:latin-serif)}
        v(9pt)
        if en {
          [is qualified for the #if doc{"doctoral"}else{"master’s"} degree through the verification of the committee.]
        } else {
          [係本委員會審議，認為符合#degree 資格標準。]
        }
        v(12pt)
        sig(if en {[Convener]}else{[召集人（簽名）]},private("convener"))
        let members=private("committee").replace("；",";").split(";").filter(x=>x!="")
        for i in range(calc.max(if doc{4}else{2},members.len())) {
          sig(if i==0{if en{[Committee members]}else{[委員]}}else{[]},members.at(i,default:""))
          v(8pt)
        }
        sig(if en{[Department Chair]}else{[系主任、所長]},private("director"))
        v(1fr)
        centerline(if en{private("defense_date")}else{[中華民國#private("defense_date")]},size:16pt,font:face)
      }
    })
  }
  let front-head(t,listed:true) = {
    show heading: it=>centerline(it.body,size:18pt,font:face)
    heading(t,numbering:none,outlined:listed)
    v(10pt)
  }
  if not meta.is_blind and has("acknowledgements") {
    page(..sheet,numbering:none,header:none,footer:none,{
      front-head(if en{[Acknowledgments]}else{[謝辭]},listed:false)
      s("acknowledgements")
    })
  }
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let work=slots.body not in (none,[],[ ])
  let chapters=seq(slots.body).any(x=>x.func()==heading)
  if has("abstract") or has("abstract-en") or chapters {
    set page(..sheet,numbering:"i",number-align:center+bottom,footer-descent:8mm,header:none)
    counter(page).update(1)
    if has("abstract") {
      front-head([中文摘要])
      {set text(font:zh-kai);s("abstract");if meta.keywords_list.len()>0{parbreak();[關鍵詞：#meta.keywords_list.join("、")]}}
      pagebreak(weak:true)
    }
    if has("abstract-en") {
      front-head([Abstract])
      {set text(font:latin-serif);s("abstract-en");if meta.keywords_en_list.len()>0{parbreak();[Keywords: #meta.keywords_en_list.join(", ")]}}
      pagebreak(weak:true)
    }
    if chapters {
      front-head(if en{[Table of Contents]}else{[目錄]},listed:false)
      show outline.entry:it=>{
        set par(first-line-indent:0pt,leading:5pt,spacing:3pt)
        block(width:100%,above:if it.level==1{6pt}else{0pt},below:2pt,it)
      }
      outline(title:none,depth:3,indent:1em)
      pagebreak(weak:true)
    }
    context {
      if query(figure.where(kind:image)).len()>0 {
        front-head(if en{[List of Figures]}else{[圖目錄]},listed:false)
        outline(title:none,target:figure.where(kind:image))
        pagebreak(weak:true)
      }
      if query(figure.where(kind:table)).len()>0 {
        front-head(if en{[List of Tables]}else{[表目錄]},listed:false)
        outline(title:none,target:figure.where(kind:table))
        pagebreak(weak:true)
      }
    }
  }
  if work or has("bibliography") or has("bib_manual") or has("appendix") {
    set page(..sheet,numbering:"1",number-align:center+bottom,footer-descent:8mm,header:none)
    counter(page).update(1)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1 {if en {[Chapter #n.first()]} else {[第#numbering("一",n.first())章]}} else {numbering("1.1",..n)}
    })
    show heading:set text(size:14pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:7pt,spacing:0pt)
    show heading:set block(width:100%,above:12pt,below:9pt,sticky:true)
    show heading.where(level:1):set text(size:18pt)
    show heading.where(level:1):set align(center)
    show heading.where(level:2):set text(size:16pt)
    show heading.where(level:1):it=>{pagebreak(weak:true);it}
    show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]},numbering:"1",gap:6pt)
    show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]},numbering:"1",gap:6pt)
    show figure:set block(above:9pt,below:9pt)
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(size:12pt)
    show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,it))
    show figure.where(kind:table):set figure.caption(position:top)
    set table(inset:4pt,align:left+top)
    show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:3pt)
    set math.equation(numbering:"(1)",number-align:right)
    slots.body
    if has("bibliography") or has("bib_manual") {
      pagebreak(weak:true)
      front-head(if en{[References]}else{[參考文獻]})
      if not has("bibliography") and has("bib_manual") {s("bib_manual")}
      if has("bibliography") {s("bibliography")}
    }
    if has("appendix") {
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let n=ns.pos()
        if n.len()==1 {if en{[Appendix #numbering("A",n.first())]}else{[附錄 #numbering("A",n.first())]}}else{numbering("A.1",..n)}
      })
      if not seq(s("appendix")).any(x=>x.func()==heading and x.at("depth",default:1)==1) {
        heading(if en{[Appendix]}else{[附錄]},numbering:none)
      }
      s("appendix")
    }
  }
  if paper {
    page(..sheet,numbering:none,header:none,footer:none,[])
  }
}
