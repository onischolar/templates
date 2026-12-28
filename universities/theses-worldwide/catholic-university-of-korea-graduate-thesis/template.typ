#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let en=m("manuscript_language")=="english"
  let phd=m("degree")=="doctor"
  let kr-degree=if phd{"박사"}else{"석사"}
  let en-degree=if has(m("degree_name_en")){m("degree_name_en")}else if phd{"Doctor of Philosophy"}else{"Master’s Degree"}
  let name=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let en-name=if meta.is_blind{""}else if has(m("author_en")){m("author_en")}else{name}
  let title=m("title")
  let t-en=if en{title}else{m("title_en")}
  let t-ko=if en{m("title_ko")}else{title}
  let school=if en{[Graduate School, The Catholic University of Korea]}else{[가톨릭대학교 대학원]}
  let dep=if en and has(m("department_en")){m("department_en")}else{m("department")}
  let private(k)=if meta.is_blind{""}else{m(k)}
  let members=if meta.is_blind{()}else{m("committee").split("\n").filter(x=>x!="")}
  let sheet=(width:185mm,height:255mm,margin:(left:25mm,right:20mm,top:30mm,bottom:30mm))
  set document(title:if has(title){title}else{"Catholic University of Korea Thesis"},author:if name==""{()}else{(name,)})
  set text(font:if en{("Times New Roman",)+latin-serif}else{zh-serif},size:11pt,lang:if en{"en"}else{"ko"},region:if en{"US"}else{"KR"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:1em,justify:true,leading:11pt,spacing:11pt)
  let c(x,size:16pt,weight:"regular")=if has(x){
    block(width:100%,{
      set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:0pt)
      align(center,text(x,size:size,weight:weight))
    })
  }
  let line(x)=if has(x){c(x,size:14pt);v(5mm)}
  let pg(content)=page(..sheet,numbering:none,header:none,footer:none,{
    set par(leading:5pt,spacing:5pt,justify:false,first-line-indent:0pt)
    content
  })
  let full= (
    has(s("body")) or has(s("abstract")) or has(s("abstract-ko")) or has(s("abstract-en"))
    or has(s("glossary"))
    or has(s("bibliography"))
    or has(s("appendix"))
    or has(s("index"))
    or has(s("bib_manual"))
    or (not meta.is_blind and (has(s("acknowledgements"))))
  )
  let committee(sign:true)={
    grid(columns:(auto,1fr,auto),column-gutter:8pt,row-gutter:12mm,align:left+top,
      ..range(if phd{5}else{3}).map(i=>(
        if en{if i==0{[Chairperson]}else{[Committee]}}else{if i==0{[위원장]}else{[위원]}},
        if sign{box(width:100%,stroke:(bottom:0.5pt),inset:(bottom:4pt),members.at(i,default:""))}else{members.at(i,default:"")},
        if sign and not en{[인]}else{[]}
      )).flatten())
  }

  let cover()={
    c(if en{en-degree+" Thesis"}else{[#m("degree_field") #kr-degree 학위논문]},size:16pt)
    v(26mm)
    c(title,size:20pt,weight:"bold")
    if has(m("subtitle")){c(m("subtitle"),size:14pt)}
    v(1fr)
    line(school)
    line(dep)
    c(if en{en-name}else{name},size:16pt)
    v(8mm)
    c(m("graduation_date"),size:16pt)
  }
  pg(cover())
  if full{
    pg(cover())
    pg({
      c(t-ko,size:20pt,weight:"bold")
      c(t-en,size:16pt)
      v(20mm)
      if has(private("supervisor")){line(if en{[Supervisor: #private("supervisor")]}else{[지도 : #private("supervisor") 교수]})}
      c(if en{[Submitted as a thesis for the degree of #en-degree]}else{[이 논문을 #m("degree_field") #kr-degree 학위논문으로 제출함]},size:16pt)
      v(1fr)
      line(m("submit_date"))
      line(school)
      line(dep)
      line(if en{en-name}else{name})
    })
    pg({
      c(if en{[The thesis #if has(en-name){[of #en-name ]}for #en-degree is approved.]}else{[#if has(name){[#name 의 ]}#m("degree_field") #kr-degree 학위논문을 인준함.]},size:18pt)
      v(18mm)
      committee(sign:m("signature")=="print")
      v(1fr)
      line(m("approval_date"))
      line(school)
    })
    if has(s("acknowledgements")) and not meta.is_blind{pg(align(horizon,s("acknowledgements")))}
  }

  let nodes(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
  let heading-exists=nodes(s("body")).any(x=>x.func()==heading)
  let major=if en{[Contents]}else{[목차]}
  let bib-title=if en{[References]}else{[참고문헌]}
  let app=if en{[Appendix]}else{[부록]}
  let part(t,cnt,listed:true)=if has(cnt){
    show heading:h=>block(width:100%,above:0pt,below:12pt,sticky:true,c(h.body,size:16pt,weight:"bold"))
    heading(t,numbering:none,outlined:listed)
    cnt
    pagebreak(weak:true)
  }
  let abs-primary=if en{if has(s("abstract")){s("abstract")}else{s("abstract-en")}}else{if has(s("abstract")){s("abstract")}else{s("abstract-ko")}}
  let abs-other=if en{s("abstract-ko")}else{s("abstract-en")}
  let abstract-page(content,english,primary,listed:true)=if has(content){
    let ab-title=if english{t-en}else{t-ko}
    part(if english{[ABSTRACT]}else{[초록]},{
      set text(font:if english{latin-serif}else{zh-serif},lang:if english{"en"}else{"ko"},region:if english{"US"}else{"KR"})
      c(ab-title,size:14pt,weight:"bold")
      c(if english{en-name}else{name},size:11pt)
      c(if english and has(m("department_en")){m("department_en")}else{dep},size:11pt)
      v(8pt)
      content
      let kw=if primary{meta.keywords_list}else if english{meta.keywords_en_list}else{()}
      if kw.len()>0{parbreak();[#strong(if english{[Keywords:]}else{[주제어:]}) #kw.join(", ")]}
    },listed:listed)
  }
  let body-anchor=<oni-local-body-start>
  if full{
    set page(..sheet,numbering:"i",number-align:center+bottom,header:none)
    counter(page).update(1)
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #it.body()
      #h(.25em)#box(width:1fr,it.fill)#h(.25em)#context {
        let start=query(body-anchor).first(default:none)
        numbering(if start!=none and it.element.location().page()>=start.location().page(){"1"}else{"i"},..counter(page).at(it.element.location()))
      }
    ]))
    if heading-exists{part(major,outline(title:none,depth:3,indent:1em),listed:false)}
    
    context if query(figure.where(kind:table)).any(x=>x.outlined){part(if en{[List of Tables]}else{[표목차]},outline(title:none,target:figure.where(kind:table)),listed:false)}
    context if query(figure.where(kind:image)).any(x=>x.outlined){part(if en{[List of Figures]}else{[그림목차]},outline(title:none,target:figure.where(kind:image)),listed:false)}
    abstract-page(abs-primary,en,true,listed:false)
    if has(s("glossary")){part(if en{[Glossary]}else{[용어 설명]},s("glossary"))}
    set page(..sheet,numbering:"1",number-align:center+bottom,header:none)
    counter(page).update(1)
    [#metadata(none)<oni-local-body-start>]
    let numbering-style(..ns)={
      let n=ns.pos()
      let i=n.last()
      if en or m("numbering_style")=="decimal"{numbering("1.1",..n)}
      else if n.len()==1{numbering("I.",i)}
      else if n.len()==2{numbering("1.",i)}
      else if n.len()==3{numbering("가.",i)}
      else if n.len()==4{numbering("(1)",i)}
      else{numbering("1)",i)}
    }
    set heading(numbering:numbering-style,supplement:if en{[Section]}else{[절]})
    show heading.where(level:1):set heading(supplement:if en{[Chapter]}else{[장]})
    show heading:h=>{
      let z=(16pt,13pt,11pt).at(h.level - 1,default:11pt)
      set text(size:z,weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
      block(width:100%,above:19pt,below:11pt,sticky:true,if h.level==1{align(center,h)}else{h})
    }
    set figure(gap:6pt,numbering:"1")
    show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[그림]})
    show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[표]})
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set text(size:10pt)
    show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:3pt)
    show table.cell:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    set math.equation(numbering:"(1)",supplement:if en{[Equation]}else{[식]})
    show footnote.entry:set text(size:9pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    s("body")
    if has(s("bib_manual")) or has(s("bibliography")){
      pagebreak(weak:true)
      heading(bib-title,numbering:none)
      if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:5pt)}
      else if has(s("bib_manual")){s("bib_manual")}
    }
    if has(s("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let n=ns.pos()
        if n.len()==1{[#app #numbering("A",n.first())]}else{numbering("A.1",..n)}
      })
      show heading.where(level:1):set heading(supplement:app)
      if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
      s("appendix")
    }
    if has(s("index")){pagebreak(weak:true);heading(if en{[Index]}else{[색인]},numbering:none);s("index")}
    if abs-other!=abs-primary and has(abs-other){pagebreak(weak:true);abstract-page(abs-other,not en,false)}
    
  }
}
