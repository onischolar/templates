#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let en=m("language")=="english"
  let phd=m("degree")=="doctor"
  let arts=m("discipline")=="humanities"
  let bound=m("edition")=="bound"
  let name=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let private(k)=if meta.is_blind{""}else{m(k)}
  let ko-name=if en and has(private("translated_name")){private("translated_name")}else{name}
  let en-name=if not en and has(private("translated_name")){private("translated_name")}else{name}
  let ko-title=if en{m("title_ko")}else{m("title")}
  let en-title=if en{m("title")}else{m("title_en")}
  let degree=if phd{[박 사 학 위 논 문]}else{[석 사 학 위 논 문]}
  let en-degree=if phd{[Doctoral Dissertation]}else{[Master’s Thesis]}
  let size=if en{(width:182mm,height:257mm)}else{(width:190mm,height:260mm)}
  let sheet=(..size,margin:if en{(x:25mm,y:30mm)}else{(top:30mm,bottom:30mm,x:25mm)})
  let frontsheet=(..size,margin:(x:25mm,y:30mm))
  let school=[가천대학교 대학원]
  let eng-school=[Graduate School of Gachon University]
  let ko-dept=m("department")
  let en-dept=m("department_en")
  let ko-major=m("major")
  let en-major=m("major_en")
  let ko-degree-field=m("degree_field")
  let en-degree-field=m("degree_field_en")
  let date=m("date")
  let pair=date.split("-")
  let valid=pair.len()==2 and pair.first().match(regex("^[0-9]{4}$"))!=none and pair.last().match(regex("^(0?[1-9]|1[0-2])$"))!=none
  let kd=if valid{[#pair.first()년 #str(int(pair.last()))월]}else{date}
  let ed=if valid{[#("January","February","March","April","May","June","July","August","September","October","November","December").at(int(pair.last()) - 1), #pair.first()]}else{date}
  let line-height=if m("line_spacing")=="double"{22pt}else if en{16.5pt}else{19.8pt}
  let lead=line-height - 11pt
  set document(title:m("title"),author:if name==""{()}else{(name,)})
  set text(font:if en{latin-serif}else{("휴먼명조",)+zh-serif},size:11pt,lang:if en{"en"}else{"ko"},region:if en{"US"}else{"KR"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:lead,spacing:lead)
  let ko(c)={set text(font:("휴먼명조",)+zh-serif,lang:"ko",region:"KR");c}
  let eng(c)={set text(font:latin-serif,lang:"en",region:"US");c}
  let linecenter(c,z:18pt,bold:false)=block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    align(center,text(c,size:z,weight:if bold{"bold"}else{"regular"}))
  })
  let k(c,z:18pt,bold:false)=ko(linecenter(c,z:z,bold:bold))
  let e(c,z:18pt,bold:false)=eng(linecenter(c,z:z,bold:bold))
  let identity()={
    if en{
      e(en-name)
      if has(en-major){e(en-major,z:14pt)}
      e(en-dept,z:14pt)
      e(eng-school)
    }else{
      k(school)
      k(ko-dept,z:14pt)
      if has(ko-major){k(ko-major,z:14pt)}
      k(ko-name)
    }
  }
  let title(inner:false)=if en{
    e(en-title,z:22pt,bold:true)
  }else{
    k(ko-title,z:22pt,bold:true)
    if inner and has(en-title){v(6pt);e(en-title,z:14pt)}
  }
  let cover(inner:false)={
    if en{e(en-degree)}else{k(degree)}
    v(1fr)
    title(inner:inner)
    if has(m("subtitle")){v(8pt);linecenter(m("subtitle"),z:14pt)}
    v(2fr)
    identity()
  }
  let blank()=page(..size,margin:0pt,numbering:none,header:none,footer:none,[])
  page(..frontsheet,numbering:none,header:none,footer:none,cover())
  if bound{blank()}
  page(..frontsheet,numbering:none,header:none,footer:none,cover(inner:true))
  page(..frontsheet,numbering:none,header:none,footer:none,{
    if en{e(en-degree);e([Supervisor: #private("supervisor")])}
    else{k(degree);k([지도교수 #private("supervisor")])}
    v(1fr)
    title(inner:true)
    v(1fr)
    if en{e([A #if phd{[dissertation]}else{[thesis]} submitted in partial fulfillment of the requirements for the degree of #en-degree-field.])}
    else{k([위 논문을 #ko-degree-field #if phd{[박사]}else{[석사]}학위 논문으로 제출함.])}
    v(12pt)
    if en{e(ed,z:14pt)}else{k(kd,z:14pt)}
    v(1fr)
    identity()
  })
  page(..frontsheet,numbering:none,header:none,footer:none,{
    if en{
      e([The #if phd{[dissertation]}else{[thesis]} of #en-name has been approved by the thesis committee in partial fulfillment of the requirements for the degree of #en-degree-field.],z:16pt)
    }else{
      k([이 논문을 #if has(ko-name){[#ko-name 의]}])
      k([#ko-degree-field #if phd{[박사]}else{[석사]}학위 논문으로 인준함.])
    }
    v(15mm)
    if en{e(ed,z:14pt)}else{k(kd,z:14pt)}
    v(15mm)
    let members=if meta.is_blind{()}else{m("committee").split("\n")}
    set text(size:14pt)
    set par(first-line-indent:0pt,justify:false,leading:4pt)
    grid(columns:(auto,1fr,auto),align:left+top,column-gutter:4pt,row-gutter:10mm,
      ..range(if phd{5}else{3}).map(i=>(
        if en{if i==0{[Committee Chair]}else{[Committee Member]}}else{if i==0{[심사위원장]}else{[심 사 위 원]}},
        [#members.at(i,default:"")],
        if en{[(Signature)]}else{[㊞]},
      )).flatten())
  })
  let terms=if en{(toc:[TABLE OF CONTENTS],fig:[LIST OF FIGURES],tab:[LIST OF TABLES],bib:[REFERENCES],appendix:[Appendix],ack:[Acknowledgements])}else{(toc:[목 차],fig:[그 림 목 차],tab:[표 목 차],bib:[참고문헌],appendix:[부 록],ack:[감사의 글])}
  let abstract-page(c,english:false,back:false)={
    let t=if english{[ABSTRACT]}else{[국문초록]}
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:20pt,align(center,text(it.body,size:16pt,weight:"bold")))
    heading(t,numbering:none,outlined:back)
    if english{e(en-title,z:14pt,bold:true)}
    else{k(ko-title,z:14pt,bold:true)}
    v(16pt)
    {
      set text(size:12pt)
      set par(first-line-indent:0pt,justify:false,leading:lead)
      align(right,if english{
        eng({en-name;parbreak();en-dept;parbreak();eng-school})
      }else{
        ko({ko-name;parbreak();ko-dept;parbreak();school})
      })
    }
    v(2*line-height)
    if english{eng(c)}else{ko(c)}
    let kw=if english{if en{meta.keywords_list.join(", ")}else{meta.keywords_en_list.join(", ")}}else{if en{m("keywords_ko")}else{meta.keywords_list.join(", ")}}
    if has(kw){v(1fr);set par(first-line-indent:0pt);[#if english{[Key words: ]}else{[주요어: ]}#kw]}
  }
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  let chapters=nodes(slots.body).any(x=>x.func()==heading)
  let firstabs=if has(s("abstract")){s("abstract")}else{s(if en{"abstract-en"}else{"abstract-ko"})}
  let lastabs=if en{s("abstract-ko")}else{s("abstract-en")}
  let front(t,c)={
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:20pt,align(center,text(it.body,size:16pt,weight:"bold")))
    heading(t,numbering:none,outlined:false)
    c
    pagebreak(weak:true)
  }
  if has(firstabs) or chapters{
    set page(..frontsheet,numbering:"i",number-align:center+bottom,header:none)
    counter(page).update(1)
    if has(firstabs){abstract-page(firstabs,english:en);pagebreak(weak:true)}
    if chapters{
      show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
        #text(it.body(),size:if it.level==1{13pt}else{11pt},weight:if it.level==1{"bold"}else{"regular"})
        #h(.25em)#box(width:1fr,it.fill)#h(.25em)#it.page()
      ]))
      front(terms.toc,outline(title:none,depth:3,indent:1em))
      context if query(figure.where(kind:table)).any(f=>f.outlined){front(terms.tab,outline(title:none,target:figure.where(kind:table)))}
      context if query(figure.where(kind:image)).any(f=>f.outlined){front(terms.fig,outline(title:none,target:figure.where(kind:image)))}
    }
  }
  set page(..sheet,numbering:"1",number-align:center+bottom,header:none,footer-descent:if en{20mm}else{15mm})
  counter(page).update(1)
  let numbers(..ns)={
    let n=ns.pos()
    let d=n.len()
    let v=n.last()
    if en{numbering("1.1",..n)}
    else if d==1{[제#(v)장]}
    else if not arts and d<=3{numbering("1.1",..n)}
    else if arts and d==2{[제#(v)절]}
    else if arts and d==3{numbering("1.",v)}
    else if arts and d==4{numbering("가.",v)}
    else if d==4 or d==5{numbering("(1)",v)}
    else{numbering("①",v)}
  }
  set heading(numbering:numbers,supplement:if en{[Section]}else{[절]})
  show heading.where(level:1):set heading(supplement:if en{[Chapter]}else{[장]})
  show heading:it=>{
    set text(size:(16pt,14pt,12pt).at(it.level - 1,default:12pt),weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    block(width:100%,sticky:true,above:2*lead,below:lead,inset:(left:if it.level>=3{1em}else{0pt}),it)
  }
  show heading.where(level:1):it=>{
    if it.numbering!=none{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    it
  }
  set figure(numbering:n=>numbering("1-1",counter(heading).get().first(),n),gap:6pt)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[그림]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[표]})
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt)
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:3pt)
  set table(inset:4pt)
  set math.equation(numbering:n=>[(#numbering("1-1",counter(heading).get().first(),n))],supplement:if en{[Equation]}else{[식]})
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  slots.body
  if has(s("bibliography")){pagebreak(weak:true);heading(terms.bib,numbering:none);render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead)}
  if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..n)=>{
      let ns=n.pos()
      if ns.len()==1{[#terms.appendix #numbering("A",ns.first())]}else{numbering("A.1",..ns)}
    })
    set figure(numbering:n=>numbering("A-1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A-1",counter(heading).get().first(),n))])
    if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
    s("appendix")
  }
  if has(s("acknowledgements")) and not meta.is_blind{pagebreak(weak:true);heading(terms.ack,numbering:none);s("acknowledgements")}
  if has(lastabs){pagebreak(weak:true);abstract-page(lastabs,english:not en,back:true)}
  if bound{blank()}
}
