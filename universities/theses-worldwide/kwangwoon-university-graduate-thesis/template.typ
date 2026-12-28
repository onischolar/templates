#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Figure],table:[Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let english=m("manuscript_language")=="english"
  let science=m("discipline")!="humanities"
  let phd=m("degree")=="doctor"
  let degree=if phd{"박사"}else{"석사"}
  let degree-name=if english{if phd{"Doctoral Dissertation"}else{"Master’s Thesis"}}else{degree+"학위청구논문"}
  let name=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let private(k)=if meta.is_blind{""}else{m(k)}
  let title=m("title")
  let school=if english{[Kwangwoon University Graduate School]}else{[광운대학교 대학원]}
  let size=(width:188mm,height:257mm)
  let sheet=(..size,margin:20mm)
  set document(title:title,author:if name==""{()}else{(name,)})
  set text(font:("신명조",)+zh-serif,size:11pt,lang:if english{"en"}else{"ko"},region:if english{"US"}else{"KR"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6.6pt,spacing:6.6pt)
  let c(x,z:20pt,w:"bold",lead:7pt)=block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:0pt)
    align(center,text(x,size:z,weight:w))
  })
  let identity()={
    c(school)
    v(10mm)
    c(m("department"))
    v(10mm)
    c(name)
  }
  let full-title()={
    c(title)
    if m("subtitle")!=""{v(5pt);c(m("subtitle"),z:14pt)}
  }
  let cover-date=m("academic_year")
  let cover()=page(..size,margin:(top:20mm,bottom:40mm,x:20mm),numbering:none,header:none,footer:none,{
    set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:0pt)
    block(width:100%,text(degree-name,size:14pt))
    v(60mm - 20mm - 14pt)
    block(width:100%,inset:(x:20mm),full-title())
    v(1fr)
    if cover-date!=""{
      c(cover-date,z:14pt)
      v(10mm)
    }
    identity()
  })
  cover()
  cover()
  page(..size,margin:(top:50mm,bottom:40mm,x:20mm),numbering:none,header:none,footer:none,{
    block(width:100%,inset:(x:20mm),full-title())
    v(15mm)
    if private("supervisor")!=""{
      c(if english{[Supervisor: #private("supervisor")]}else{[지도교수 #private("supervisor")]},z:14pt)
      v(10pt)
    }
    c(if english{[Submitted in partial fulfilment of the requirements for the #degree-name.]}else{[이 논문을 #m("degree_field") #degree 학위 청구논문으로 제출함.]},z:14pt)
    v(1fr)
    if m("submit_date")!=""{
      c(m("submit_date"),z:14pt)
      v(20mm)
    }
    identity()
  })
  page(..size,margin:(top:50mm,bottom:30mm,x:25mm),numbering:none,header:none,footer:none,{
    c(if english{[The #degree-name #if name!=""{[of #name ]}is approved.]}else{[#if name!=""{[#name 의 ]}#m("degree_field") #degree 학위논문을 인준함]},z:20pt,lead:7pt)
    v(20mm)
    let members=if meta.is_blind{()}else{m("committee").split("\n")}
    set text(size:16pt,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    grid(columns:(auto,1fr,auto),column-gutter:7pt,row-gutter:10mm,align:left+top,
      ..range(if phd{5}else{3}).map(i=>(
        if english{if i==0{[Chair]}else{[Member]}}else{if i==0{[심사위원장]}else{[심사위원]}},
        [#members.at(i,default:"")],
        if english{[]}else{[인]}
      )).flatten())
    v(1fr)
    c(school)
    v(10mm)
    c(m("approval_date"),z:14pt,w:"regular")
  })
  let front(t,cnt,listed:true)={
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:13pt,c(it.body,z:16pt))
    heading(t,numbering:none,outlined:listed)
    cnt
    pagebreak(weak:true)
  }
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  let chapters=nodes(slots.body).any(x=>x.func()==heading)
  let words=if english{
    (ack:[Acknowledgements],kr:[논문요지],en:[Abstract],toc:[Contents],fig:[List of Figures],photos:[List of Photographs],tab:[List of Tables],bib:[References],appendix:[Appendix])
  }else{
    (ack:[감사의 말],kr:[논문요지],en:[Abstract],toc:[본문차례],fig:[그림차례],photos:[사진차례],tab:[표차례],bib:[참고문헌],appendix:[부록])
  }
  if has("abstract") or has("abstract-en") or has("abstract-ko") or chapters or (not meta.is_blind and has("acknowledgements")){
    set page(..sheet,numbering:"i",number-align:center+bottom,header:none)
    counter(page).update(1)
    let pagenum(loc)={
      let start=query(<kwangwoon-body>).first(default:none)
      if start!=none and loc.page()>=start.location().page(){"1"}else{"i"}
    }
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),size:11pt)
      #h(.25em)#box(width:1fr,it.fill)#h(.25em)#context numbering(pagenum(it.element.location()),..counter(page).at(it.element.location()))
    ]))
    if not meta.is_blind and has("acknowledgements"){front(words.ack,s("acknowledgements"))}
    if english and has("abstract-ko"){front(words.kr,{set text(lang:"ko",region:"KR");s("abstract-ko")})}
    let primary-ko=if has("abstract"){s("abstract")}else{s("abstract-ko")}
    if not english and primary-ko not in (none,[],[ ]){front(words.kr,{
      primary-ko
      if meta.keywords_list.len()>0{v(6.6pt);[#strong[주제어:] #meta.keywords_list.join(", ")]}
    })}
    let en-abs=if english{s("abstract")}else{s("abstract-en")}
    if en-abs not in (none,[],[ ]){
      front(words.en,{
        set text(lang:"en",region:"US")
        en-abs
        let kw=if english{meta.keywords_list}else{meta.keywords_en_list}
        if kw.len()>0{v(6.6pt);[#strong[Keywords:] #kw.join(", ")]}
      })
    }
    if chapters{
      front(words.toc,outline(title:none,depth:3,indent:1em),listed:false)
      context if query(figure.where(kind:image)).any(f=>f.outlined){front(words.fig,outline(title:none,target:figure.where(kind:image)),listed:false)}
      if has("photos"){front(words.photos,s("photos"),listed:false)}
      context if query(figure.where(kind:table)).any(f=>f.outlined){front(words.tab,outline(title:none,target:figure.where(kind:table)),listed:false)}
    }
  }
  set page(..sheet,numbering:"1",number-align:center+bottom,header:none)
  counter(page).update(1)
  [#metadata(none)<kwangwoon-body>]
  let number(..ns)={
    let n=ns.pos()
    let i=n.last()
    let l=n.len()
    if m("heading_style")=="roman"{
      if l<=3{numbering("I.",i)}else if l==4{numbering("1.",i)}else if l==5{numbering("가.",i)}else{numbering("(1)",i)}
    }else if english{numbering("1.1",..n)}
    else if l==1{[제 #i 장]}
    else if l==2{[제 #i 절]}
    else if l==3{[제 #i 항]}
    else if l==4{numbering("1.",i)}
    else if l==5{numbering("가.",i)}
    else{numbering("(1)",i)}
  }
  set heading(numbering:number,supplement:if english{[Section]}else{[절]})
  show heading.where(level:1):set heading(supplement:if english{[Chapter]}else{[장]})
  show heading:it=>{
    let z=(16pt,13pt,11pt).at(it.level - 1,default:11pt)
    set text(size:z,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    block(width:100%,above:13pt,below:6.6pt,sticky:true,if it.level==1{align(center,it)}else{it})
  }
  set figure(gap:5pt,numbering:"1")
  show figure.caption:set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[그림]})
  show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[표]})
  show figure.where(kind:image):set figure.caption(position:if science{bottom}else{top})
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:3pt)
  set table(inset:4pt)
  set math.equation(numbering:"(1)",supplement:if english{[Equation]}else{[식]})
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  slots.body
  if has("bibliography"){pagebreak(weak:true);heading(words.bib,numbering:none);render-bib(s("bibliography"),size:11pt,leading:6.6pt)}
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[#words.appendix #numbering("A",n.first())]}else{numbering("A.1",..n)}
    })
    if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
    s("appendix")
  }
  if has("index"){pagebreak(weak:true);heading(if english{[Index]}else{[색인]},numbering:none);s("index")}
}
