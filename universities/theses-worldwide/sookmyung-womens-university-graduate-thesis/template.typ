#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib,oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let en=m("manuscript_language")=="english"
  let phd=m("degree")=="doctor"
  let degree=if phd{[박사 학위논문]}else{[석사 학위논문]}
  let endegree=if phd{[Dissertation for the Degree of Doctor of Philosophy]}else{[Thesis for the Degree of Master]}
  let named=not meta.is_blind
  let person=if named{meta.authors.map(a=>a.name).first(default:"")}else{""}
  let private(k)=if named{m(k)}else{""}
  let ztitle=if en{m("title_ko")}else{m("title")}
  let etitle=if en{m("title")}else{m("title_en")}
  let zhname=if en and has(private("author_translation")){private("author_translation")}else{person}
  let enname=if not en and has(private("author_translation")){private("author_translation")}else{person}
  let korean(c)={set text(font:("신명조",)+zh-serif,lang:"ko",region:"KR");c}
  let english(c)={set text(font:latin-serif,lang:"en",region:"US");c}
  let centerline(x,z:16pt)=block(width:100%,{
    set text(size:z,weight:"regular")
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    align(center,x)
  })
  let k(c,z:16pt)=korean(centerline(c,z:z))
  let e(c,z:14pt)=english(centerline(c,z:z))
  let department-ko=m("department")
  let department-en=m("department_en")
  let school-ko=[숙명여자대학교 대학원]
  let school-en=[Sookmyung Women's University]
  let date=m("approval_month")
  let ds=date.split("-")
  let valid=ds.len()==2 and ds.first().match(regex("^[0-9]{4}$"))!=none and ds.last().match(regex("^(0?[1-9]|1[0-2])$"))!=none
  let kd=if valid{[#ds.first()년 #str(int(ds.last()))월]}else{date}
  let ed=if valid{[#("January","February","March","April","May","June","July","August","September","October","November","December").at(int(ds.last()) - 1) #ds.first()]}else{date}
  let sheet=(paper:"a4",margin:(top:38mm,bottom:38mm,left:35mm,right:35mm))
  set document(title:m("title"),author:if person==""{()}else{(person,)})
  let leading=8.8pt
  set text(font:if en{latin-serif}else{("신명조",)+zh-serif},size:11pt,lang:if en{"en"}else{"ko"},region:if en{"US"}else{"KR"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:leading,spacing:leading)
  let ko-cover()={
    k(degree)
    v(12mm)
    if en{
      e(etitle,z:20pt)
      if has(ztitle){v(4pt);k(ztitle,z:14pt)}
    }else{
      if has(ztitle){k(ztitle,z:20pt)}
      if has(etitle){v(4pt);e(etitle,z:14pt)}
    }
    v(1fr)
    k(school-ko,z:20pt)
    k(department-ko)
    k(zhname,z:20pt)
  }
  page(paper:"a4",margin:(top:57mm,bottom:57mm,x:40mm),numbering:none,header:none,footer:none,ko-cover())
  if en{
    page(paper:"a4",margin:(top:30mm,bottom:35mm,x:30mm),numbering:none,header:none,footer:none,{
      e(endegree,z:12pt)
      v(25mm)
      e(etitle,z:16pt)
      v(1fr)
      e([by])
      e(enname)
      v(1fr)
      e(department-en)
      e([The Graduate School])
      e(school-en)
    })
    page(paper:"a4",margin:35mm,numbering:none,header:none,footer:none,{
      e(etitle,z:16pt)
      v(60mm)
      e([by])
      e(enname)
      v(10pt)
      e([A #if phd{[Dissertation]}else{[Thesis]} submitted to the],z:12pt)
      e(department-en,z:12pt)
      e([and the Graduate School of],z:12pt)
      e(school-en,z:12pt)
      e([in partial fulfillment of the requirements for the degree of],z:12pt)
      e(if phd{[Doctor of Philosophy]}else{[Master]},z:12pt)
      v(14pt)
      e([In charge of major work: #private("supervisor_en")],z:12pt)
      v(1fr)
      e(ed)
    })
    page(paper:"a4",margin:35mm,numbering:none,header:none,footer:none,{
      e(etitle,z:14pt)
      v(14mm)
      e([This certifies that the degree of #m("degree_name") of #enname is approved by],z:12pt)
      v(15mm)
      for n in range(if phd{5}else{3}){
        line(length:100%,stroke:.5pt)
        grid(columns:(1fr,auto),align:left+top,[#if n==0{[Chair of Committee]}else{[Committee Member]}],[(Signature)])
        v(6mm)
      }
      v(1fr)
      e([The Graduate School],z:14pt)
      e(school-en)
      e(ed)
    })
  }else{
    page(paper:"a4",margin:(top:57mm,bottom:57mm,x:40mm),numbering:none,header:none,footer:none,ko-cover())
    page(paper:"a4",margin:35mm,numbering:none,header:none,footer:none,{
      k(degree)
      v(15mm)
      k(ztitle,z:20pt)
      if has(etitle){v(4pt);e(etitle)}
      v(1fr)
      k([지도교수 #private("supervisor")])
      v(10mm)
      k([이 논문을 #m("degree_name") #if phd{[박사]}else{[석사]} 학위 논문으로 제출함])
      v(10mm)
      k(kd)
      v(20mm)
      k(school-ko,z:20pt)
      k(department-ko)
      k(zhname,z:20pt)
    })
    page(paper:"a4",margin:35mm,numbering:none,header:none,footer:none,{
      k([#if has(zhname){[#zhname 의 ]}#m("degree_name") #if phd{[박사]}else{[석사]} 학위 청구 논문을 인준함])
      v(15mm)
      k(ztitle,z:20pt)
      if has(etitle){v(4pt);e(etitle)}
      v(1fr)
      k(kd)
      v(15mm)
      align(center,grid(columns:(auto,60mm,auto),align:left+top,row-gutter:8mm,column-gutter:5pt,
        ..range(if phd{5}else{3}).map(i=>(korean(text(if i==0{[심사위원장]}else{[위　원]},size:16pt)),[],[(인)])).flatten()))
      v(20mm)
      k(school-ko)
    })
  }
  let words=if en{
    (ack:[ACKNOWLEDGEMENTS],toc:[TABLE OF CONTENTS],tab:[LIST OF TABLES],fig:[LIST OF FIGURES],app:[LIST OF APPENDICES],abbr:[ABBREVIATIONS],kor:[ABSTRACT IN KOREAN],eng:[ABSTRACT],bib:[REFERENCES],appendix:[Appendix],index:[INDEX])
  }else{
    (ack:[감사의 글],toc:[목 차],tab:[표 목 차],fig:[그림목차],app:[부록목차],abbr:[약어],kor:[국문초록],eng:[ABSTRACT],bib:[참고문헌],appendix:[부록],index:[색인])
  }
  let front(t,c,listed:true)={
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:18pt,align(center,text(it.body,size:16pt,weight:"regular")))
    heading(t,numbering:none,outlined:listed)
    c
    pagebreak(weak:true)
  }
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  let chapters=nodes(slots.body).any(x=>x.func()==heading)
  if has(s("acknowledgements")) and named{
    page(..sheet,numbering:none,header:none,footer:none,{
      centerline(words.ack,z:16pt)
      v(18pt)
      s("acknowledgements")
    })
  }
  let merge-primary(k) = {
    let a = s("abstract")
    let b = s(k)
    if b in (none, [], [ ]) or b == a { a }
    else if a in (none, [], [ ]) { b }
    else { a; parbreak(); b }
  }
  let kor=if en{s("abstract-ko")}else{merge-primary("abstract-ko")}
  let eng=if en{merge-primary("abstract-en")}else{s("abstract-en")}
  if chapters or has(kor) or has(s("abbreviations")){
    set page(..sheet,numbering:"i",number-align:center+bottom,header:none,footer-descent:18mm)
    counter(page).update(1)
    let pagenum(loc)={
      let start=query(<sookmyung-body>).first(default:none)
      if start!=none and loc.page()>=start.location().page(){"1"}else{"i"}
    }
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),size:if it.level==1{12pt}else{11pt})
      #h(.25em)#box(width:1fr,it.fill)#h(.25em)#context numbering(pagenum(it.element.location()),..counter(page).at(it.element.location()))
    ]))
    if chapters{
      front(words.toc,outline(title:none,depth:3,indent:1em))
      context if query(figure.where(kind:table)).any(f=>f.outlined){front(words.tab,outline(title:none,target:figure.where(kind:table)))}
      context if query(figure.where(kind:image)).any(f=>f.outlined){front(words.fig,outline(title:none,target:figure.where(kind:image)))}
      if has(s("appendix")){front(words.app,outline(title:none,target:heading.where(supplement:words.appendix)))}
    }
    if has(s("abbreviations")){front(words.abbr,s("abbreviations"))}
    if has(kor){
      korean(front(words.kor,{
        if en{
          centerline(ztitle,z:14pt)
          if named{centerline(zhname,z:11pt)}
          centerline([#school-ko #department-ko],z:11pt)
          v(18pt)
        }
        kor
        let keys=if en{m("keywords_ko")}else{meta.keywords_list.join(", ")}
        if has(keys){v(1fr);line(length:100%,stroke:1.5pt);[주제어: #keys]}
      }))
    }
  }
  set page(..sheet,numbering:"1",number-align:center+bottom,header:none,footer-descent:18mm)
  counter(page).update(1)
  [#metadata(none)<sookmyung-body>]
  let heads(..a)={
    let n=a.pos()
    let v=n.last()
    let depth=n.len()
    if m("numbering")=="chapter" and depth<=3{
      let label=if en{("Chapter","Section","Clause").at(depth - 1)}else{("장","절","항").at(depth - 1)}
      if en{[#label #v]}else{[제#v#label]}
    }else if m("numbering")=="chapter"{
      if depth==4{numbering("1.",v)}else if depth==5{if en{numbering("A.",v)}else{numbering("가.",v)}}else{numbering("1)",v)}
    }else if depth==1{numbering("I.",v)}
    else if depth==2{numbering("1.",v)}
    else if depth==3{numbering("1)",v)}
    else if depth==4{if en{numbering("a)",v)}else{numbering("가)",v)}}
    else if depth==5{numbering("(1)",v)}
    else{if en{numbering("(a)",v)}else{numbering("(가)",v)}}
  }
  set heading(numbering:heads,supplement:if en{[Section]}else{[절]})
  show heading.where(level:1):set heading(supplement:if en{[Chapter]}else{[장]})
  show heading:it=>{
    set text(size:(16pt,14pt,12pt).at(it.level - 1,default:12pt),weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    block(width:100%,sticky:true,above:18pt,below:leading,inset:(left:calc.min(it.level - 1,4)*1em),it)
  }
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[그림]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[표]})
  show figure.caption:set text(size:10pt)
  show figure.where(kind:table):it=>{
    show figure.caption:set text(weight:"bold")
    it
  }
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt)
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:3pt)
  set table(inset:4pt)
  set math.equation(numbering:"(1)",supplement:if en{[Equation]}else{[식]})
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  slots.body
  if has(s("bibliography")){
    pagebreak(weak:true)
    heading(words.bib,numbering:none)
    let es=slots.at("bib_entries",default:())
    if es.len()>0 and es.all(e=>e.label==none){
      render-bib(s("bib_manual"),size:11pt,leading:leading)
      let east=("ko","zh","ja")
      for lang in east{
        let group=es.filter(e=>e.lang.starts-with(lang))
        if group.len()>0{oni-bib-default(entries:group,mode:"hanging",hanging-indent:1em,leading:leading,entry-spacing:leading)}
      }
      let rest=es.filter(e=>not east.any(l=>e.lang.starts-with(l)))
      if rest.len()>0{oni-bib-default(entries:rest,mode:"hanging",hanging-indent:1em,leading:leading,entry-spacing:leading)}
    }else{render-bib(s("bibliography"),size:11pt,leading:leading,entry-spacing:leading)}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(supplement:words.appendix,numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[#words.appendix #n.first()]}else{numbering("1.1",..n)}
    })
    show heading.where(level:1):set heading(supplement:words.appendix)
    if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
    s("appendix")
  }
  if has(s("index")){pagebreak(weak:true);heading(words.index,numbering:none);s("index")}
  if has(eng){
    pagebreak(weak:true)
    english({
      show heading:it=>block(width:100%,sticky:true,above:0pt,below:14pt,align(center,text(it.body,size:16pt,weight:"regular")))
      heading(words.eng,numbering:none)
      e(etitle,z:14pt)
      v(14pt)
      if named{e(enname,z:12pt)}
      e(department-en,z:12pt)
      e([The Graduate School],z:12pt)
      e(school-en,z:12pt)
      v(2*leading)
      eng
      let kw=if en{meta.keywords_list}else{meta.keywords_en_list}
      if kw.len()>0{v(1fr);line(length:100%,stroke:1.5pt);[Key words: #kw.join(", ")]}
    })
  }
}
