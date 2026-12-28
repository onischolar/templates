#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let english=m("manuscript_language")=="english"
  let phd=m("degree")=="doctor"
  let name=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let private(k)=if meta.is_blind{""}else{m(k)}
  let title=m("title")
  let degree=if phd{"박사"}else{"석사"}
  let title-degree=if m("degree_field")!=""{m("degree_field")}else{degree}
  let english-degree=if m("degree_field_en")!=""{m("degree_field_en")}else{if phd{"Doctor of Philosophy"}else{"Master of Science"}}
  let doc-term=if phd{"Dissertation"}else{"Master’s Thesis"}
  let sheet=(paper:"a4",margin:(top:25mm,bottom:25mm,left:25mm,right:25mm))
  set document(title:title,author:if name==""{()}else{(name,)})
  set text(font:zh-serif,size:11pt,lang:if english{"en"}else{"ko"},region:if english{"US"}else{"KR"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6.6pt,spacing:6.6pt)
  let centerline(x,z:16pt,w:"regular",leading:6pt)=block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:leading,spacing:0pt)
    align(center,text(x,size:z,weight:w))
  })
  let university=if english{[The Graduate School \ of the University of Ulsan]}else{[울 산 대 학 교 대 학 원]}
  let department=if english{[Department of #m("department_en")]}else{m("department")}
  let covers(t)=page(paper:"a4",margin:(top:40mm,bottom:40mm,x:40mm),header:none,footer:none,numbering:none,t)
  covers({
    centerline(if english{english-degree}else{[#title-degree 학위논문]},z:14pt)
    v(28mm)
    centerline(title,z:if english{16pt}else{20pt},leading:9pt)
    if not english and m("title_en")!=""{v(4pt);centerline(m("title_en"),z:16pt,leading:8pt)}
    v(1fr)
    centerline(university,z:if english{14pt}else{16pt})
    v(6pt)
    centerline(department,z:14pt)
    v(6pt)
    centerline(name,z:16pt)
  })
  if english{
    page(paper:"a4",margin:(top:50mm,bottom:40mm,x:40mm),numbering:none,header:none,footer:none,{
      centerline(title,z:16pt,leading:8pt)
      v(16mm)
      centerline([Supervisor : #private("supervisor")],z:14pt)
      v(7pt)
      centerline([A #doc-term],z:14pt)
      centerline([Submitted to],z:14pt)
      centerline([the Graduate School of the University of Ulsan],z:14pt)
      centerline([In partial Fulfillment of the Requirements],z:14pt)
      centerline([for the Degree of],z:12pt)
      centerline(english-degree,z:14pt)
      centerline([by],z:12pt)
      centerline(name,z:14pt)
      v(1fr)
      centerline(department,z:14pt)
      centerline([University of Ulsan, Korea],z:14pt)
      centerline(m("conferral_date_en"),z:14pt)
    })
    page(paper:"a4",margin:(top:50mm,bottom:40mm,x:40mm),numbering:none,header:none,footer:none,{
      centerline(title,z:16pt,leading:8pt)
      v(7pt)
      centerline([This certifies that the #lower(doc-term) \ of #name is approved.],z:11pt)
      v(1fr)
      set par(first-line-indent:0pt,justify:false,leading:4pt)
      let members=if meta.is_blind{()}else{m("committee").split("\n")}
      grid(columns:(auto,1fr),align:left+top,column-gutter:7pt,row-gutter:16pt,
        ..range(if phd{5}else{3}).map(i=>(if i==0{[Committee Chair Dr.]}else{[Committee Member Dr.]},[#members.at(i,default:"")])).flatten())
      v(1fr)
      centerline(department,z:14pt)
      centerline([University of Ulsan, Korea],z:14pt)
      centerline(m("conferral_date_en"),z:14pt)
    })
  }else{
    page(paper:"a4",margin:(top:60mm,bottom:40mm,x:40mm),numbering:none,header:none,footer:none,{
      centerline(title,z:20pt,leading:8pt)
      v(12mm)
      centerline([지 도 교 수 #private("supervisor")],z:14pt)
      v(25mm)
      centerline([이 논문을 #title-degree 학위 논문으로 제출함],z:16pt)
      v(14pt)
      centerline(m("conferral_date"),z:16pt)
      v(1fr)
      centerline(university,z:16pt)
      centerline(department,z:16pt)
      centerline(name,z:16pt)
    })
    page(paper:"a4",margin:(top:60mm,bottom:40mm,x:40mm),numbering:none,header:none,footer:none,{
      v(25mm)
      centerline([ #if name!=""{[#name 의 ]}#title-degree 학위 논문을 인준함],z:16pt)
      v(1fr)
      set par(first-line-indent:0pt,justify:false)
      let members=if meta.is_blind{()}else{m("committee").split("\n")}
      align(center,block(width:88%,{
        grid(columns:(auto,1fr,auto),align:left+top,column-gutter:6pt,row-gutter:12pt,
          ..range(if phd{5}else{3}).map(i=>([심사위원],[#members.at(i,default:"")],[인])).flatten())
      }))
      v(1fr)
      centerline(university,z:16pt)
      centerline(m("conferral_date"),z:16pt)
    })
  }
  let words=if english{
    (ack:[Acknowledgements],summary:[Abstract],contents:[Table of Contents],symbols:[List of Symbols],tables:[List of Tables],images:[List of Figures],bib:[References],app:[Appendix],secondary:[국문요약])
  }else{
    (ack:[감사의 글],summary:[국문요약],contents:[차례],symbols:[기호설명],tables:[표목차],images:[그림목차],bib:[참고문헌],app:[부록],secondary:[Abstract])
  }
  let next()=pagebreak(weak:true)
  let front(t,c,listed:true)={
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:13.2pt,centerline(it.body,z:16pt,w:"bold"))
    heading(t,outlined:listed,numbering:none)
    c
    next()
  }
  let nodes(c)=if c.has("children"){c.children}else{(c,)}
  let chapters=nodes(slots.body).any(x=>x.func()==heading)
  let primary-abstract=if not english and not has("abstract"){s("abstract-ko")}else{s("abstract")}
  if primary-abstract not in (none,[],[ ]) or chapters or has("symbols") or (not meta.is_blind and has("acknowledgements")){
    let label-for(loc)={
      let x=query(<ulsan-main>).first(default:none)
      if x!=none and loc.page()>=x.location().page(){"1"}else{"i"}
    }
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),size:11pt)
      #h(.25em)#box(width:1fr,it.fill)#h(.25em)#context numbering(label-for(it.element.location()),..counter(page).at(it.element.location()))
    ]))
    set page(..sheet,numbering:"i",number-align:center+bottom,header:none)
    counter(page).update(1)
    if has("acknowledgements") and not meta.is_blind{front(words.ack,s("acknowledgements"))}
    if primary-abstract not in (none,[],[ ]){
      front(words.summary,{
        primary-abstract
        if not english and has("abstract") and has("abstract-ko"){block(width:100%,above:8pt,below:8pt,text(weight:"regular",style:"normal",[국문 초록은 기본 초록 항목에서 출력됩니다. 두 항목의 내용을 하나의 국문 초록으로 합쳐 주십시오.]))}
        if meta.keywords_list.len()>0{v(13.2pt);[#strong[ #if english{[Keywords:]}else{[주제어:]} ] #meta.keywords_list.join(", ")]}
      })
    }
    if chapters{
      front(words.contents,outline(title:none,depth:3,indent:1em),listed:false)
      context if query(figure.where(kind:table)).any(f=>f.outlined){front(words.tables,outline(title:none,target:figure.where(kind:table)),listed:false)}
      context if query(figure.where(kind:image)).any(f=>f.outlined){front(words.images,outline(title:none,target:figure.where(kind:image)),listed:false)}
    }
    if has("symbols"){front(words.symbols,s("symbols"))}
  }
  set page(..sheet,numbering:"1",number-align:center+bottom,header:none)
  counter(page).update(1)
  [#metadata(none)<ulsan-main>]
  set heading(numbering:"1.1",supplement:if english{[Section]}else{[절]})
  show heading.where(level:1):set heading(supplement:if english{[Chapter]}else{[장]})
  show heading:it=>{
    let z=(16pt,14pt,12pt,11pt).at(it.level - 1,default:11pt)
    set text(weight:"bold",size:z)
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    block(width:100%,above:13.2pt,below:6.6pt,sticky:true,it)
  }
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[표]})
  show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[그림]})
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set table(inset:5pt)
  set math.equation(numbering:"(1)",supplement:if english{[Equation]}else{[식]})
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  slots.body
  if has("bibliography"){next();heading(numbering:none,words.bib);render-bib(s("bibliography"),size:11pt,leading:6.6pt)}
  if has("appendix"){
    next()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[#if english{[Appendix]}else{[부록]} #numbering("A",n.first())]}else{numbering("A.1",..n)}
    })
    if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
    s("appendix")
  }
  let secondary=if english{s("abstract-ko")}else{s("abstract-en")}
  if secondary not in (none,[],[ ]){
    next()
    set text(lang:if english{"ko"}else{"en"},region:if english{"KR"}else{"US"})
    heading(numbering:none,words.secondary)
    secondary
    if not english and meta.keywords_en_list.len()>0{v(13.2pt);[#strong[Keywords:] #meta.keywords_en_list.join(", ")]}
  }
}
