#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let name=if named{meta.authors.map(a=>a.name).first(default:"")}else{""}
  let en=m("manuscript_language")=="English"
  let phd=m("degree")=="Doctor"
  let deg=if phd{"박사"}else{"석사"}
  let degree=[#if has(m("degree_field")){[#m("degree_field") ]}#deg 학위논문]
  let private(k)=if named{m(k)}else{""}
  let ko-name=if named and has(m("author_ko")){m("author_ko")}else{name}
  let en-name=if named and has(m("author_en")){m("author_en")}else{name}
  let kt=if en and has(m("title_ko")){m("title_ko")}else{meta.title}
  let et=if en{meta.title}else{m("title_en")}
  let a4=m("edition")=="A4 editing"
  let hard=m("edition")=="Hardcover"
  let soft=m("edition")=="Softcover"
  let sheet=if a4{(paper:"a4",margin:(left:40mm,right:40mm,top:38mm,bottom:38mm))}else{(width:190mm,height:260mm,margin:(left:30mm,right:30mm,top:30mm,bottom:30mm))}
  let active=("abstract","abstract-ko","abstract-en","nomenclature","body","appendix","bibliography","bib_manual","acknowledgements").any(k=>has(s(k)))
  let lead=8.4pt
  let next()=pagebreak(weak:true)
  let fnt=if en{latin-serif}else{zh-serif}
  set document(title:meta.title,author:if has(name){(name,)}else{()},keywords:meta.keywords_list)
  set text(font:fnt,size:10.5pt,lang:if en{"en"}else{"ko"},region:if en{"US"}else{"KR"},top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1em,all:true),justify:true)
  let ko(x)=text(font:zh-serif,lang:"ko",region:"KR",x)
  let eng(x)=text(font:latin-serif,lang:"en",region:"US",x)
  let c(x,z:16pt)=if has(x){block(width:100%,{set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt);align(center,text(x,size:z))})}
  let cp(content,top:40mm,bg:white,color:black)=page(..sheet,margin:(left:sheet.margin.at("left",default:30mm),right:sheet.margin.at("right",default:30mm),top:if a4{top+10mm}else{top},bottom:if a4{57mm}else{30mm}),numbering:none,header:none,footer:none,fill:bg,{
    set text(fill:color)
    content
  })
  // Final binding dimensions are 190 × 260 mm; A4 is the editing sheet before trimming.
  cp({
    c(ko(degree))
    v(15mm)
    c(ko(kt),z:22pt)
    if has(m("subtitle")){c(ko([- #m("subtitle") -]),z:14pt)}
    v(15mm)
    if has(private("advisor")){c(ko([지 도 교 수 #private("advisor")]))}
    if has(private("coadvisor")){c(ko([공동지도교수 #private("coadvisor")]),z:14pt)}
    v(1fr)
    c(ko(m("degree_date")))
    v(10mm)
    c(ko([동 의 대 학 교 대 학 원]))
    v(10mm)
    c(ko(m("department")))
    v(10mm)
    c(ko(ko-name))
  },bg:if hard{black}else if soft{rgb("#d8d8d8")}else{white},color:if hard{rgb("#e6c569")}else{black})
  if active{
    cp({
      c(ko(degree))
      v(15mm)
      c(ko(kt),z:22pt)
      if has(m("subtitle")){c(ko([- #m("subtitle") -]),z:14pt)}
      v(15mm)
      if has(private("advisor")){c(ko([지 도 교 수 #private("advisor")]))}
      if has(private("coadvisor")){c(ko([공동지도교수 #private("coadvisor")]),z:14pt)}
      v(1fr)
      c(ko([이 논문을 #degree 으로 제출함]))
      c(ko(m("approval_date")))
      v(10mm)
      c(ko([동 의 대 학 교 대 학 원]))
      v(10mm)
      c(ko(m("department")))
      v(10mm)
      c(ko(ko-name))
    },top:45mm)
    if named and (has(name) or has(private("committee"))){
      cp({
        c(ko([#ko-name#text("의") #degree#text("을") \ 인준함]),z:22pt)
        v(16mm)
        let members=private("committee").split("\n").filter(x=>x!="")
        let n=if phd{5}else if has(private("coadvisor")){4}else{3}
        set text(size:16pt,font:zh-serif,lang:"ko")
        grid(columns:(auto,1fr,auto),column-gutter:10pt,row-gutter:12mm,align:left+top,
          ..range(n).map(i=>(
            if i==0{if phd{[위원장]}else{[주심]}}else{[위 원]},
            box(width:100%,stroke:(bottom:.5pt),inset:(bottom:4pt),members.at(i,default:"")),
            [인],
          )).flatten())
        v(1fr)
        c(ko(m("approval_date")))
        v(15mm)
        c(ko([동의대학교대학원]))
      },top:45mm)
    }
    let folio(n)=context align(center,counter(page).display(n))
    let descent=if a4{64pt}else{41pt}
    set page(..sheet,numbering:"i",footer:folio("i"),footer-descent:descent)
    counter(page).update(1)
    show heading:set text(weight:"bold",size:16pt)
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
    let part(t,b,listed:true)=if has(b){
      next()
      {
        show heading:h=>block(width:100%,above:0pt,below:16pt,sticky:true,align(center,h.body))
        heading(level:1,numbering:none,outlined:listed,t)
      }
      b
    }
    let abs-ko=if has(s("abstract-ko")){s("abstract-ko")}else if not en{s("abstract")}else{none}
    let abs-en=if has(s("abstract-en")){s("abstract-en")}else if en{s("abstract")}else{none}
    if has(abs-ko){
      next()
      c(ko(kt),z:14pt)
      v(10mm)
      c(ko(ko-name),z:12pt)
      v(10mm)
      c(ko([동의대학교 대학원 #m("department")]),z:12pt)
      v(10mm)
      {
        show heading:h=>block(width:100%,above:0pt,below:8pt,sticky:true,c(ko([요 약]),z:12pt))
        heading(level:1,numbering:none,ko([국문초록]))
      }
      oni-passage("ko",abs-ko)
      if not en and meta.keywords_list.len()>0{v(8pt);[주제어: #meta.keywords_list.join(", ")]}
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
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      if nodes(s("body")).any(x=>x.func()==heading){part(ko([목 차]),outline(title:none,depth:4),listed:false)}
      for (t,k) in ((ko([표 목차]),table),(ko([그림목차]),image)){
        context if query(figure.where(kind:k)).any(x=>x.outlined){part(t,outline(title:none,target:figure.where(kind:k)),listed:false)}
      }
    }
    part(ko([용어 및 기호설명]),s("nomenclature"))
    next()
    set page(..sheet,numbering:"1",footer:folio("1"),footer-descent:descent)
    counter(page).update(1)
    [#metadata(none)<oni-local-body-start>]
    counter(heading).update(0)
    let num(..ns)={
      let n=ns.pos()
      if m("numbering_style")=="Decimal"{if n.len()==1{numbering("1.",..n)}else{numbering("1.1",..n)}}
      else if n.len()==1{numbering("I.",n.last())}
      else if n.len()==2{numbering("1.",n.last())}
      else if n.len()==3{numbering("1)",n.last())}
      else if n.len()==4{numbering("(1)",n.last())}
      else{numbering("①",n.last())}
    }
    set heading(numbering:num,supplement:if en{[Section]}else{[절]})
    show heading.where(level:1):set heading(supplement:if en{[Chapter]}else{[장]})
    show heading.where(level:1):h=>{next();block(width:100%,above:0pt,below:lead+7pt,sticky:true,align(center,h))}
    show heading.where(level:2):set text(size:12pt)
    show heading.where(level:3):set text(size:10.5pt)
    show heading.where(level:4):set text(size:10.5pt,weight:"regular",style:"italic")
    show heading.where(level:5):set text(size:10.5pt,weight:"regular",style:"italic")
    show footnote.entry:set text(size:9pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    set figure(numbering:"1",gap:6pt)
    show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[그림]})
    show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[표]})
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:c=>context block(width:100%,sticky:true,align(if c.kind==table{left}else{center},[
      #if c.numbering!=none{[#sym.lt#c.supplement #c.counter.display(c.numbering)#sym.gt ]}
      #c.body
    ]))
    show figure.caption:set text(size:10.5pt)
    show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    set table(align:left+top)
    show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    s("body")
    if has(s("appendix")){
      next()
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:if en{[Appendix]}else{[부록]})
      show heading.where(level:1):set heading(supplement:if en{[Appendix]}else{[부록]})
      show heading.where(level:1):h=>context{
        next()
        block(width:100%,above:0pt,below:lead,sticky:true,align(center,strong([#if en{[Appendix]}else{[부록]} #numbering("A",counter(heading).get().first()) #h.body])))
      }
      if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading(level:1,if en{[Supplementary Material]}else{[보충자료]})}
      s("appendix")
    }
    if has(s("bibliography")) or has(s("bib_manual")){
      next()
      heading(level:1,numbering:none,if en{[References]}else{[참고문헌]})
      if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:5pt,entry-spacing:5pt)}
      else{s("bib_manual")}
    }
    if has(abs-en){
      next()
      c(eng(et),z:14pt)
      v(10mm)
      c(eng(en-name),z:12pt)
      v(10mm)
      c(eng(emph([ #if has(m("department_en")){[#m("department_en"), ]}Graduate School, Dong Eui University])),z:12pt)
      v(10mm)
      {show heading:h=>block(width:100%,above:0pt,below:8pt,sticky:true,c([Abstract],z:12pt));heading(level:1,numbering:none)[Abstract]}
      eng(abs-en)
      let kw=if en{meta.keywords_list}else{meta.keywords_en_list}
      if kw.len()>0{v(8pt);[Keywords: #kw.join(", ")]}
    }
    if named and has(s("acknowledgements")){next();heading(level:1,numbering:none,if en{[Acknowledgements]}else{[감사의 글]});s("acknowledgements")}
  }
}
