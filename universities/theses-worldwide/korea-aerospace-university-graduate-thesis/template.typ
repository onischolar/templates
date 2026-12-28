#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let en=m("manuscript_language")=="English"
  let phd=m("degree")=="Doctor"
  let printed=m("edition")=="Print"
  let named=not meta.is_blind
  let name=if named{meta.authors.map(a=>a.name).first(default:"")}else{""}
  let private(k)=if named{m(k)}else{""}
  let ko-name=if named and has(m("author_ko")){m("author_ko")}else{name}
  let en-name=if named and has(m("author_en")){m("author_en")}else{name}
  let ko-title=if en{m("title_ko")}else{meta.title}
  let en-title=if en{meta.title}else{m("title_en")}
  let degree-ko=if phd{"박사"}else{"석사"}
  let degree-en=if has(m("degree_name_en")){m("degree_name_en")}else if phd{"Doctor of Philosophy"}else{"Master’s Degree"}
  let school-ko=[한국항공대학교 대학원]
  let school-en=[The Graduate School \ Korea Aerospace University]
  let en-dep=if has(m("department_en")){m("department_en")}else{m("department")}
  let en-advisor=if has(private("advisor_en")){private("advisor_en")}else{private("advisor")}
  let active=("body","abstract","abstract-ko","abstract-en","acknowledgements","appendix","bibliography","bib_manual","nomenclature","index").any(k=>has(s(k)))
  let sheet=(width:182mm,height:257mm)
  set document(title:meta.title,author:if named and has(name){(name,)}else{()},keywords:meta.keywords_list)
  set text(font:if en{latin-serif}else{zh-serif},lang:if en{"en"}else{"ko"},region:if en{"US"}else{"KR"},size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:5.5pt,spacing:5.5pt,first-line-indent:(amount:1em,all:true),justify:true)
  let next()=pagebreak(weak:true)
  let c(x,z:16pt)=if has(x){block(width:100%,{set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false);align(center,text(x,size:z))})}
  let ko(x)=text(font:zh-serif,lang:"ko",region:"KR",x)
  let english(x)=text(font:latin-serif,lang:"en",region:"US",x)
  let cover-kor()={
    c(ko([#m("degree_field")#degree-ko 학위논문]),z:16pt)
    v(30mm)
    c(ko(ko-title),z:21pt)
    c(english(en-title),z:16pt)
    v(1fr)
    c(ko(school-ko))
    c(ko(m("department")))
    c(ko(ko-name))
    v(25mm)
    c(ko(m("graduation_date")))
  }
  let cover-eng()={
    c(english(en-title),z:18pt)
    v(20mm)
    c([A Thesis in],z:14pt)
    c(en-dep,z:14pt)
    v(12mm)
    if has(en-name){c([By],z:14pt);c(en-name,z:14pt)}
    v(12mm)
    c([Submitted in Partial Fulfillment of the Requirements for the Degree of #degree-en],z:14pt)
    v(1fr)
    c(en-dep,z:14pt)
    c(school-en,z:14pt)
    v(10mm)
    c(m("graduation_date"),z:14pt)
  }
  let page-cover(content,black-cover:false,english-cover:false)=page(..sheet,
    margin:if english-cover{(left:30mm,right:20mm,top:40mm,bottom:30mm)}else{(left:40mm,right:30mm,top:30mm,bottom:30mm)},
    numbering:none,header:none,footer:none,fill:if black-cover{black}else{white},{
      set text(fill:if black-cover{rgb("#dbc368")}else{black})
      set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
      content
    })
  if printed{page-cover(cover-kor(),black-cover:true);if active{page(..sheet,numbering:none,header:none,footer:none,[])}}
  if not printed or active{
    page-cover(if en{cover-eng()}else{cover-kor()},english-cover:en)
  }
  if active{
    if not en{
      page-cover({
        if has(private("advisor")){c(ko([지도교수 #private("advisor")]),z:14pt)}
        if has(private("coadvisor")){c(ko([(공동지도교수 #private("coadvisor"))]),z:14pt)}
        v(30mm)
        c(ko(ko-title),z:21pt)
        c(english(en-title),z:16pt)
        v(1fr)
        c(ko([이 논문을 #m("degree_field") #degree-ko 학위 논문으로 제출함]),z:14pt)
        v(12mm)
        c(ko(m("submission_date")),z:14pt)
        v(10mm)
        c(ko(school-ko),z:16pt)
        c(ko(m("department")),z:14pt)
        v(10mm)
        c(ko(ko-name),z:14pt)
      })
    }
    if named and (has(name) or has(private("committee"))){
      page-cover({
        c(if en{en-title}else{ko([#ko-name 의 #m("degree_field") #degree-ko])},z:if en{18pt}else{21pt})
        v(15mm)
        c(if en{[This certifies that the #if phd{[dissertation]}else{[master’s thesis]} of #en-name is approved.]}else{ko([학위 논문을 인준함])},z:14pt)
        v(10mm)
        if not en and has(m("approval_date")){align(right,ko(m("approval_date")))}
        v(10mm)
        text(size:14pt,if en{[Dissertation Committee]}else{ko([학위논문 심사위원회])})
        let members=private("committee").split("\n").filter(x=>x!="")
        grid(columns:(auto,1fr),column-gutter:8pt,row-gutter:11mm,align:left+top,
          ..range(if phd{5}else{3}).map(i=>(
            text(size:11pt,if en{if i==0{[Supervisor:]}else{[Member:]}}else{ko(if i==0{[위원장]}else{[위원]})}),
            box(width:100%,stroke:(bottom:.5pt),inset:(bottom:5pt),text(size:11pt,members.at(i,default:""))),
          )).flatten())
        v(1fr)
        c(if en{school-en}else{ko(school-ko)},z:16pt)
        if en{c(m("approval_date"),z:14pt)}
      })
    }
    set page(..sheet,margin:(left:25mm,right:15mm,top:30mm,bottom:30mm),numbering:"i",number-align:center+bottom,header:none)
    counter(page).update(1)
    show heading:set text(size:14pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(width:100%,above:11pt,below:11pt,sticky:true)
    let part(t,b,listed:true,z:14pt)=if has(b){
      next()
      {
        show heading:h=>block(width:100%,above:0pt,below:18pt,sticky:true,align(center,text(size:z,h.body)))
        heading(level:1,numbering:none,outlined:listed,t)
      }
      b
    }
    let abs-primary=if has(s("abstract")){s("abstract")}else if en{s("abstract-en")}else{s("abstract-ko")}
    let abs-other=if en{s("abstract-ko")}else{s("abstract-en")}
    let keywords-ko=if has(m("keywords_ko")){m("keywords_ko")}else if not en{meta.keywords_list.join(", ")}else{""}
    let keywords-en=if en{meta.keywords_list.join(", ")}else{meta.keywords_en_list.join(", ")}
    if named{part(if en{[ACKNOWLEDGEMENTS]}else{ko([감 사 의 글])},s("acknowledgements"))}
    if has(abs-primary){
      part(if en{[SUMMARY]}else{ko([국문요약])},{
        if not en{c(ko(ko-title),z:14pt);v(12pt)}
        abs-primary
        let kw=if en{keywords-en}else{keywords-ko}
        if has(kw){v(14pt);[#if en{[Keywords:]}else{ko([주제어:])} #kw]}
      },z:if en{16pt}else{14pt})
    }
    let nodes(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
    let anchor=<oni-local-body-start>
    {
      show outline.entry:e=>link(e.element.location(),e.indented(e.prefix(),[
        #e.body() #h(.25em)#box(width:1fr,e.fill)#h(.25em)#context {
          let start=query(anchor).first(default:none)
          numbering(if start!=none and e.element.location().page()>=start.location().page(){"1"}else{"i"},..counter(page).at(e.element.location()))
        }
      ]))
      if nodes(s("body")).any(x=>x.func()==heading){part(if en{[TABLE OF CONTENTS]}else{ko([목 차])},outline(title:none,depth:3))}
      context if query(figure.where(kind:image)).any(x=>x.outlined){part(if en{[LIST OF FIGURES]}else{ko([그림목차])},outline(title:none,target:figure.where(kind:image)))}
      context if query(figure.where(kind:table)).any(x=>x.outlined){part(if en{[LIST OF TABLES]}else{ko([표 목차])},outline(title:none,target:figure.where(kind:table)))}
    }
    part(if en{[NOMENCLATURE]}else{ko([기호 설명])},s("nomenclature"))
    next()
    set page(..sheet,margin:(left:25mm,right:15mm,top:30mm,bottom:30mm),numbering:"1",number-align:center+bottom)
    counter(page).update(1)
    [#metadata(none)<oni-local-body-start>]
    counter(heading).update(0)
    let num(..ns)={
      let n=ns.pos()
      if en or m("numbering_style")=="Decimal"{numbering("1.1",..n)}
      else if n.len()==1{[제#n.first()장]}
      else if m("numbering_style")=="Chapter-section" and n.len()==2{[제#n.last()절]}
      else{numbering("1.1",..n)}
    }
    set heading(numbering:num,supplement:if en{[Section]}else{[절]})
    show heading.where(level:1):set heading(supplement:if en{[Chapter]}else{[장]})
    show heading:h=>context{
      let z=if h.level==1{14pt}else if h.level==2{12pt}else{11pt}
      set text(size:z,weight:"bold")
      if h.level==1 and h.numbering!=none and en{
        next()
        block(width:100%,above:0pt,below:18pt,sticky:true,align(center,[CHAPTER #counter(heading).display("1") \ #upper(h.body)]))
      }else{
        if h.level==1{next()}
        block(width:100%,above:12pt,below:8pt,sticky:true,if h.level==1{align(center,h)}else{h})
      }
    }
    set figure(gap:6pt)
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[그림]})
    show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[표]})
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    set table(align:left+top)
    set math.equation(numbering:"(1)",supplement:if en{[Equation]}else{[식]})
    show heading.where(level:1):h=>context{
      if h.numbering!=none{
        let ch=counter(heading).get().first()
        set figure(numbering:n=>[#ch.#n])
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
      }
      h
    }
    // Figures are numbered using the active chapter (caption and reference share the same location).
    set figure(numbering:n=>[#counter(heading).get().first().#n])
    s("body")
    if has(s("bibliography")) or has(s("bib_manual")){
      next()
      heading(level:1,numbering:none,if en{[REFERENCES]}else{ko([참고문헌])})
      let entries=s("bib_entries")
      if has(entries){
        if has(s("bib_manual")){s("bib_manual");parbreak()}
        for group in (entries.filter(e=>e.lang=="ko"),entries.filter(e=>e.lang!="ko")){
          if group.len()>0{oni-bib-default(mode:"hanging",entries:group.sorted(key:e=>e.at("order",default:e.index)),hanging-indent:18pt,leading:5pt,entry-spacing:5pt)}
        }
      }else if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,hanging-indent:18pt,leading:5pt)}
      else{s("bib_manual")}
    }
    if has(s("appendix")){
      next()
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:if en{[Appendix]}else{[부록]})
      show heading.where(level:1):h=>context{
        next()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        block(width:100%,above:0pt,below:12pt,sticky:true,align(center,strong([#if en{[Appendix]}else{[부록]} #counter(heading).display("A") #h.body])))
      }
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading(level:1,if en{[Supplementary material]}else{[보충자료]})}
      s("appendix")
    }
    if has(s("index")){next();heading(level:1,numbering:none,if en{[INDEX]}else{[색인]});s("index")}
    if has(abs-other) and abs-other!=abs-primary{
      next()
      set text(font:if en{zh-serif}else{latin-serif},lang:if en{"ko"}else{"en"},region:if en{"KR"}else{"US"})
      {
        show heading.where(level:1):h=>block(width:100%,above:0pt,below:18pt,sticky:true,align(center,text(size:16pt,weight:"bold",h.body)))
        heading(level:1,numbering:none,if en{[국 문 초 록]}else{[ABSTRACT]})
      }
      c(if en{ko-title}else{en-title},z:14pt)
      v(10mm)
      align(right,{
        set par(first-line-indent:0pt,justify:false,spacing:5pt)
        if has(if en{ko-name}else{en-name}){if en{ko-name}else{en-name};parbreak()}
        if has(if en{m("department")}else{en-dep}){if en{m("department")}else{en-dep};parbreak()}
        if en{school-ko}else{school-en}
        let a=if en{private("advisor")}else{en-advisor}
        if has(a){parbreak();[#if en{[지도교수:]}else{[Advisor:]} #a]}
      })
      v(10mm)
      abs-other
      let kw=if en{keywords-ko}else{keywords-en}
      if has(kw){v(14pt);[#if en{[주제어:]}else{[Keywords:]} #kw]}
    }
    if printed{
      next()
      page(..sheet,numbering:none,header:none,footer:none,[])
      page(..sheet,numbering:none,header:none,footer:none,fill:black,[])
    }
  }
}
