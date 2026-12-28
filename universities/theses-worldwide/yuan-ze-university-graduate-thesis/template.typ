#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let doc=m("degree")=="doctor"
  let paper=m("edition")=="print"
  let english=m("lang").starts-with("en")
  let numeric=m("heading_style")=="numeric"
  let degree=if doc{"博士"}else{"碩士"}
  let candidate=if meta.is_blind {""}else{meta.authors.map(a=>a.name).first(default:"")}
  let private(k)=if meta.is_blind {""}else{m(k)}
  let title=m("title")
  let face=if english{latin-serif}else{zh-kai}
  let lead=if english and m("line_height")=="2"{12pt}else if english{6pt}else{7pt}
  let body-size=if english{12pt}else{14pt}
  let sheet=(paper:"a4",margin:(top:3.5cm,bottom:2cm,left:4cm,right:2cm))
  let cover-sheet=(paper:"a4",margin:(top:72pt,bottom:72pt,x:90pt))
  let approval-sheet=(paper:"a4",margin:(top:45.35pt,bottom:35.45pt,x:70.9pt))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=slots.body
  let chunks=seq(body)
  let chapters=chunks.any(x=>x.func()==heading)
  let work=body not in (none,[],[ ])
  let centered(c,size:14pt,face:face,weight:"regular",leading:5pt)=block(width:100%,{
    set par(first-line-indent:0pt,leading:leading,spacing:0pt,justify:false)
    align(center,text(font:face,size:size,weight:weight,c))
  })
  let mark=align(center+horizon,pdf.artifact(image("assets/watermark.png",width:2in,alt:"元智大學浮水印")))
  let signature(n)=block(width:100%,{
    text(size:12pt,n)
    v(18pt)
    line(length:100%,stroke:.5pt)
  })
  set document(title:title,author:if candidate==""{()}else{(candidate,)})
  set text(font:face,size:body-size,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead)
  page(..cover-sheet,numbering:none,header:none,footer:none,background:none,{
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
    v(32pt)
    centered([元　智　大　學],size:24pt,face:zh-kai,weight:"bold")
    v(42pt)
    centered(m("department"),size:28pt,face:zh-kai,leading:8pt)
    v(28pt)
    centered([#degree 論文],size:24pt,face:zh-kai)
    v(44pt)
    centered(title,size:14pt,face:zh-kai,leading:6pt)
    v(1fr)
    align(center,block(width:82%,{
      set text(font:zh-kai,size:18pt)
      grid(columns:(auto,1fr),column-gutter:9pt,row-gutter:18pt,align:left+top,
        [研 究 生：],candidate,
        [指導教授：],private("supervisor"),
      )
    }))
    v(1fr)
    centered([中 華 民 國 #m("date")],size:18pt,face:zh-kai)
    v(18pt)
  })
  if candidate!="" or chapters or has("abstract") or has("abstract-en"){
    page(..cover-sheet,numbering:none,header:none,footer:none,background:mark,{
      [#metadata(none) <yzu-title-page>]
      set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
      centered(title,size:14pt,face:zh-kai,leading:5pt)
      if m("title_en")!=""{v(5pt);centered(m("title_en"),size:14pt,face:latin-serif,leading:5pt)}
      v(22pt)
      set text(font:zh-kai,size:14pt)
      grid(columns:(auto,1fr,auto,1fr),column-gutter:5pt,row-gutter:9pt,align:left+top,
        [研 究 生：],candidate,[Student:],private("author_en"),
        [指導教授：],private("supervisor"),[Advisor:],private("supervisor_en"),
      )
      v(30pt)
      centered([元　智　大　學],size:14pt,face:zh-kai)
      centered(m("department"),size:14pt,face:zh-kai)
      centered(degree+"論文",size:14pt,face:zh-kai)
      v(16pt)
      {
        set text(font:latin-serif,size:14pt)
        set par(first-line-indent:0pt,leading:5pt,spacing:0pt)
        align(center,{
          if doc{[A Dissertation]}else{[A Thesis]}
          v(15pt)
          if m("department_en")!=""{[Submitted to #m("department_en")];linebreak()}
          if m("college_en")!=""{m("college_en");linebreak()}
          [Yuan Ze University]
          linebreak()
          [in Partial Fulfillment of the Requirements]
          linebreak()
          [for the Degree of]
          linebreak()
          if m("degree_en")!=""{m("degree_en")}else{if doc{[Doctor of Philosophy]}else{[Master of Science]}}
          if m("major_en")!=""{linebreak();[in];linebreak();m("major_en")}
          if m("date_en")!=""{linebreak();m("date_en")}
          linebreak()
          [Chungli, Taiwan, Republic of China.]
        })
      }
      v(1fr)
      centered([中華民國 #m("date")],size:14pt,face:zh-kai)
    })
  }
  if paper and not meta.is_blind and (candidate!="" or has("approval")){
    page(..approval-sheet,numbering:none,header:none,footer:none,background:mark,{
      [#metadata(none) <yzu-approval-page>]
      if has("approval"){s("approval")}else{
        set text(font:zh-kai,size:12pt)
        set par(first-line-indent:0pt,leading:5pt,spacing:0pt)
        centered([元智大學#degree 班研究生],size:16pt,face:zh-kai)
        centered([論文口試委員審定書],size:16pt,face:zh-kai)
        centered([YZU #if doc{[Doctorate]}else{[Master]} Program],size:16pt,face:latin-serif)
        centered([Verification Letter from the Oral Examination Committee],size:16pt,face:latin-serif)
        v(14pt)
        centered(m("semester"),size:14pt,face:zh-kai)
        v(16pt)
        [#m("department") #candidate 君，學號 #private("student_id")]
        v(8pt)
        [所提之論文：#title]
        v(8pt)
        [經本委員會審議，認為符合#degree 資格標準。]
        v(10pt)
        {set text(font:latin-serif,size:12pt);[Department of #m("department_en")];parbreak();[Name: #private("author_en") #h(1fr) Student No.: #private("student_id")];parbreak();[Thesis: #m("title_en")];parbreak();[Fulfill the #if doc{[Doctoral]}else{[Master’s]} Degree’s Requirement; reviewed and verified by this committee.]}
        v(12pt)
        [口試委員 Oral Examination Committee Members：]
        let members=private("committee").replace("；",";").split(";").filter(x=>x!="")
        grid(columns:(1fr,1fr),column-gutter:16pt,row-gutter:9pt,align:left+bottom,
          ..range(calc.max(6,members.len()+calc.rem(members.len(),2))).map(i=>signature(members.at(i,default:""))),
        )
        v(14pt)
        grid(columns:(auto,1fr),column-gutter:9pt,row-gutter:11pt,align:left+bottom,
          [指導教授 Advisor：],signature(private("supervisor")),
          [系主任（所長） Head of Dept.：],signature(private("director")),
        )
        v(17pt)
        centered([中華民國 #private("defense_date")],size:12pt,face:zh-kai)
      }
    })
  }
  let fronthead(t,listed:true)={
    show heading:it=>centered(it.body,size:20pt,weight:"regular")
    heading(t,numbering:none,outlined:listed)
    v(12pt)
  }
  if has("abstract") or has("abstract-en") or has("acknowledgements") or chapters or has("symbols"){
    set page(..sheet,numbering:"i",number-align:center+bottom,footer-descent:10mm,header:none,background:mark)
    counter(page).update(3)
    if has("abstract"){
      centered(title,size:14pt,face:zh-kai)
      v(18pt)
      grid(columns:(1fr,1fr),align:(left+top,right+top),[學生：#candidate],[指導教授：#private("supervisor")])
      v(20pt)
      centered([元　智　大　學#m("department")],size:14pt,face:zh-kai)
      v(18pt)
      {show heading:it=>centered([摘要],size:14pt,face:zh-kai);heading(if english{[Chinese Abstract]}else{[中文摘要]},numbering:none,outlined:true)}
      v(12pt)
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();[關鍵詞：#meta.keywords_list.join("、")]}
      pagebreak(weak:true)
    }
    if has("abstract-en"){
      set text(font:latin-serif,size:14pt)
      centered(m("title_en"),size:14pt,face:latin-serif)
      v(18pt)
      grid(columns:(1fr,1fr),align:(left+top,right+top),[Student: #private("author_en")],[Advisors: #private("supervisor_en")])
      v(18pt)
      centered([Submitted to #m("department_en")],size:14pt,face:latin-serif)
      centered(m("college_en"),size:14pt,face:latin-serif)
      centered([Yuan Ze University],size:14pt,face:latin-serif)
      v(14pt)
      {show heading:it=>centered([ABSTRACT],size:14pt,face:latin-serif);heading(if english{[ABSTRACT]}else{[英文摘要]},numbering:none,outlined:true)}
      v(12pt)
      s("abstract-en")
      if meta.keywords_en_list.len()>0{parbreak();[Keywords: #meta.keywords_en_list.join(", ")]}
      pagebreak(weak:true)
    }
    if not meta.is_blind and has("acknowledgements"){fronthead(if english{[Acknowledgements]}else{[誌謝]});s("acknowledgements");pagebreak(weak:true)}
    if chapters{
      fronthead(if english{[Table of Contents]}else{[目錄]})
      {
        set text(font:face,size:14pt)
        set par(first-line-indent:0pt,leading:4pt,spacing:3pt)
        let title-label=if english{[Inside Cover]}else{[書名頁]}
        let approval-label=if english{[Verification Letter]}else{[論文口試委員審定書]}
        grid(columns:(auto,1fr,auto),column-gutter:4pt,align:left,
          link(<yzu-title-page>,title-label),repeat([.],gap:3pt),[i],
        )
        v(3pt)
        grid(columns:(auto,1fr,auto),column-gutter:4pt,align:left,
          if paper and not meta.is_blind and (candidate!="" or has("approval")){link(<yzu-approval-page>,approval-label)}else{approval-label},repeat([.],gap:3pt),[ii],
        )
        v(3pt)
      }
      show outline.entry:e=>{
        set text(font:face,size:14pt,weight:"regular")
        set par(first-line-indent:0pt,leading:4pt,spacing:3pt)
        block(width:100%,above:if e.level==1{6pt}else{0pt},below:2pt,e)
      }
      outline(title:none,depth:3,indent:1em)
      pagebreak(weak:true)
    }
    context {
      if query(figure.where(kind:table)).len()>0{fronthead(if english{[List of Tables]}else{[表目錄]});outline(title:none,target:figure.where(kind:table));pagebreak(weak:true)}
      if query(figure.where(kind:image)).len()>0{fronthead(if english{[List of Figures]}else{[圖目錄]});outline(title:none,target:figure.where(kind:image));pagebreak(weak:true)}
    }
    if has("symbols"){fronthead(if english{[List of Symbols]}else{[符號說明]});s("symbols");pagebreak(weak:true)}
  }
  if work or has("bibliography") or has("appendix"){
    set page(..sheet,numbering:"1",number-align:center+bottom,footer-descent:10mm,header:none,background:mark)
    counter(page).update(1)
    let body-numbering=(..ns)=>{
      let n=ns.pos()
      if english{numbering("1.1",..n)}
      else if numeric{if n.len()==1{numbering("一、",n.first())}else{numbering("1-1",..n)}}
      else if n.len()==1{[第#numbering("一",n.first())章、]}
      else if n.len()==2{[第#numbering("一",n.last())節]}
      else if n.len()==3{
        let v=numbering("一",n.last())
        for (a,b) in (("一","壹"),("二","貳"),("三","參"),("四","肆"),("五","伍"),("六","陸"),("七","柒"),("八","捌"),("九","玖"),("十","拾")){v=v.replace(a,b)}
        v
      }
      else if n.len()==4{numbering("一、",n.last())}
      else if n.len()==5{numbering("1、",n.last())}
      else{numbering("(1)",n.last())}
    }
    set heading(numbering:body-numbering)
    show ref:it=>{
      let target=it.element
      if target!=none and target.func()==heading and target.numbering==body-numbering and it.form=="normal" and it.supplement==auto{
        let nums=counter(heading).at(target.location())
        let chapter=[第#numbering("一",nums.first())章]
        let name=if english{if nums.len()==1{[Chapter #nums.first()]}else{[Section #numbering("1.1",..nums)]}}else if nums.len()==1{chapter}else if numeric{[第 #numbering("1-1",..nums) 節]}else{chapter+[第#numbering("一",nums.at(1))節]+if nums.len()>2{numbering(body-numbering,..nums)}else{[]}}
        link(it.target,name)
      }else{it}
    }
    show heading:set text(font:face,size:14pt,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:0pt)
    show heading:set block(width:100%,above:10pt,below:8pt,sticky:true)
    show heading.where(level:1):set text(size:20pt)
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set block(below:21pt)
    show heading.where(level:3):it=>pad(left:1em,it)
    show heading.where(level:4):it=>pad(left:2em,it)
    show heading.where(level:5):it=>pad(left:3em,it)
    show heading.where(level:6):it=>pad(left:4em,it)
    show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[圖]},numbering:"1",gap:6pt)
    show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[表]},numbering:"1",gap:6pt)
    show figure:set block(above:8pt,below:8pt)
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(font:face,size:12pt)
    show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(if it.kind==table{left}else{center},it))
    show figure.where(kind:table):set figure.caption(position:top)
    set table(inset:4pt,align:left+top)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    set math.equation(numbering:"(1)",number-align:right)
    let first=true
    for x in chunks{
      if x.func()==heading and x.at("depth",default:1)==1{
        if not first{pagebreak(weak:true)}
        counter(footnote).update(0)
        first=false
      }
      x
    }
    if has("bibliography"){
      pagebreak(weak:true)
      fronthead(if english{[References]}else{[參考文獻]})
      render-bib(slots.bibliography,size:body-size,leading:lead,entry-spacing:lead)
    }
    let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { (if english{"Appendix "}else{"附錄 "}) + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[節])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附錄]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has("appendix"){pagebreak(weak:true);render-appendix(s("appendix"))}
  }
}
