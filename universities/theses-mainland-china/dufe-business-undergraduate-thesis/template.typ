#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  set footnote(numbering: page-footnotes("①"))
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ("",[],[ ],none)
  let blind=m("is_blind")==true
  let authors=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(v=>v!="")}
  let title=m("title")
  let subtitle=m("subtitle")
  let cn=zh-serif+latin-serif
  let tx(x,z:12pt,f:cn,b:false)=text(x,size:z,font:f,weight:if b{"bold"}else{"regular"},top-edge:z,bottom-edge:0pt)
  let flat(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,flat(x))
  let school=[东北财经大学]
  let school-year=if has(m("graduation_year")){[#school #m("graduation_year") 届本科毕业论文]}else{[#school 本科毕业论文]}
  let br()=pagebreak(weak:true)
  let marker=<dufe-division>
  let loc=<dufe-outline-destination>
  let mark(k,l)=[#metadata((k,l))<dufe-division>]
  let all()=query(marker)
  let at(p)=all().filter(k=>k.location().page()<=p).at(-1,default:none)
  let start(k)=all().find(q=>q.value.first()==k).location().page()
  let folio(p)={
    let q=at(p)
    if q==none{""}else{
      let k=q.value.first()
      let r=if k in ("en","zh") {if all().any(x=>x.value.first()=="zh"){"zh"}else{"en"}}else if k=="toc"{"toc"}else{"body"}
      str(p - start(r) + 1)
    }
  }
  set document(title:title,author:authors)
  set page(paper:"a4",margin:(x:20mm,y:20mm),header:none,footer:none)
  set text(font:cn,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(leading:10pt,spacing:10pt,first-line-indent:(amount:24pt,all:true),justify:true)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page[
      #v(70pt)
      #mid(tx([东北财经大学本科毕业论文],z:16pt,b:true))
      #v(80pt)
      #mid(tx(title,z:22pt,f:zh-sans,b:true))
      #if has(subtitle){v(12pt);mid(tx([——#subtitle],z:18pt,f:zh-sans,b:true))}
      #context{
        let fields=(([作　　者],authors.join("、")),([学　　院],m("college")),([专　　业],m("major")),([年　　级],m("class_year")),([学　　号],m("student_id")),([指导教师],m("advisor")),([研究方向],m("research_direction")),([答辩日期],[]),([成　　绩],[]))
        let row(lab,value)=block(width:100%,above:0pt,below:0pt,grid(columns:(68pt,202pt),align:(left+top,center+top),
          [#set par(first-line-indent:0pt);#tx(lab,z:16pt,f:zh-sans)],
          block(above:0pt,below:0pt,width:100%,stroke:(bottom:.55pt),mid(tx(value,z:16pt,f:zh-kai)))))
        let rows=fields.map(((k,v))=>row(k,v))
        let full-height=rows.map(x=>measure(x).height).sum()
        let t-height=measure(block(width:481pt,mid(tx(title,z:22pt,f:zh-sans,b:true)))).height
        let extra=calc.max(0pt,(full-height - 144pt) + t-height - 22pt)
        let top-gap=calc.max(48pt,110pt - 1.4 * extra)
        let gap=calc.max(12pt,25pt - extra/7)
        v(top-gap)
        pad(left:164pt)[#for (i,item) in rows.enumerate(){item;if i < 8{v(gap)}}]
      }
    ]
  }
  let header=context{
    let p=here().page()
    let q=at(p)
    if q!=none{
      let (k,l)=q.value
      let htext=if k=="body"{if blind or calc.odd(p - start("body") + 1){title}else{school-year}}else{l}
      place(top,dy:29.5pt,block(width:100%,mid(tx(htext,z:10.5pt,b:true))+v(2pt)+line(length:100%,stroke:1.2pt)+v(.8pt)+line(length:100%,stroke:.4pt)))
    }
  }
  let footer=context place(bottom,dy:-15pt,block(width:100%,mid(tx(folio(here().page()),z:10.5pt,f:latin-serif))))
  set page(header:header,footer:footer,header-ascent:0pt,footer-descent:0pt)
  let ht(l,z:16pt,f:zh-sans,top:57pt)={
    v(top)
    block(width:100%,sticky:true,above:0pt,below:0pt,mid(tx(l,z:z,f:f,b:true)))
    v(18pt)
  }
  if has(s("abstract")){
    mark("zh",[摘要])
    ht([摘　要])
    s("abstract")
    if has(m("keywords")){
      parbreak();v(12pt)
      let k=m("keywords")
      flat([#tx([关键词],z:14pt,f:zh-sans) ：#tx(k.replace(regex("[；;、,，]+ *"),"　"),f:zh-sans)])
    }
    br()
  }
  if has(s("abstract-en")){
    mark("en",[ABSTRACT])
    ht([ABSTRACT],f:latin-serif,top:28pt)
    {set text(font:latin-serif);s("abstract-en")
     if has(m("keywords_en")){parbreak();v(13pt);flat([#tx([Key words],z:14pt,f:latin-serif,b:true): #m("keywords_en").replace(regex("[；，、,]+ *"),"; ")])}}
    br()
  }
  let hn(..ns)={
    let a=ns.pos();let n=a.last()
    if a.len()==1{numbering("一、",n)}else if a.len()==2{numbering("（一）",n)}else if a.len()==3{numbering("1.",n)}
    else if a.len()==4{numbering("（1）",n)}else{numbering("①",n)}
  }
  let numbered(it)=if it.numbering!=none{
    let vals=counter(heading).at(it.location())
    [#numbering(it.numbering,..vals)]
  }
  context if query(heading).any(h=>h.outlined and h.level<=2){
    mark("toc",[目录])
    ht([目　录])
    show outline.entry:e=>context{
      let a=query(loc).find(x=>x.value==e.element.location())
      if a!=none{
        block(width:100%,above:0pt,below:11.4pt,flat(link(a.location(),[
          #tx([#numbered(e.element)#e.element.body],f:zh-fangsong+latin-serif)
          #h(4pt)#box(width:1fr,repeat([.],gap:1pt))#h(4pt)#folio(a.location().page())
        ])))
      }
    }
    outline(title:none,depth:2)
    br()
  }
  mark("body",[])
  ht(title,f:zh-sans)
  if has(subtitle){mid(tx([——#subtitle],z:15pt));v(18pt)}
  set heading(numbering:hn)
  show heading:it=>context{
    let l=it.level
    let meta-it=[#metadata(it.location())<dufe-outline-destination>]
    let value=[#meta-it#numbered(it)#it.body]
    if l>=4{[#value。]}else{
      block(width:100%,sticky:true,above:if l==1{15.6pt}else{7.8pt},below:if l==1{15.6pt}else{7.8pt},
        pad(left:24pt,flat(tx(value,z:if l==1{14pt}else{12pt},f:if l==1{zh-sans}else{cn}))))
    }
  }
  show footnote.entry:set text(font:cn,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure:set align(center)
  set table(inset:(x:3pt,y:2pt),stroke:(x,y)=>(left:if x==0{none}else{.5pt},right:none,top:.5pt,bottom:.5pt))
  show table:set text(font:cn,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.caption:it=>flat(tx(it,z:10.5pt,f:zh-sans,b:true))
  show figure.where(kind:table):it=>{
    show figure.caption:c=>context flat(grid(columns:(65pt,1fr,65pt),align:(left,center,right),
      tx([表 #c.counter.display(c.numbering)],z:10.5pt,f:zh-sans,b:true),
      tx(c.body,z:10.5pt,f:zh-sans,b:true),[]))
    it
  }
  set math.equation(numbering:i=>[（#i）式],number-align:right+horizon)
  let body=s("body")
  if body.has("children"){
    let in-run=false
    for item in body.children{
      if item.func()==heading{
        in-run=item.depth>=4
        item
      }else if item.func()==parbreak and in-run{[ ];in-run=false}
      else{item;if item.func()!=[ ].func() {in-run=false}}
    }
  }else{body}
  let section(k,l)={
    br();mark(k,l);v(55pt)
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:16pt,mid([#metadata(it.location())<dufe-outline-destination>#tx(it.body,z:14pt,f:zh-sans)]))
    heading(l,numbering:none)
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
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
      if bare==none{heading(numbering:none)[附录]}else{bare}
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
  if has(s("appendix")){pagebreak(weak:true);render-appendix(s("appendix"), bare:{section("appendix",[附录])})}
  if has(s("bibliography")){
    section("refs",[主要参考文献])
    let entries=slots.at("bib_entries",default:())
    if entries.len()>0{
      let manual=slots.at("bib_manual", default: none)
      if has(manual){render-bib(manual,size:12pt,leading:10pt,entry-spacing:10pt);parbreak()}
      if entries.any(e=>e.label!=none){
        oni-bib-default(mode:"hanging",entries:entries,leading:10pt,entry-spacing:10pt)
      }else{
      let is-cn=e=>e.at("lang",default:"")=="zh"
      let seq=entries.filter(is-cn)+entries.filter(e=>not is-cn(e)).sorted(key:e=>e.at("order",default:e.index))
      for (i,e) in seq.enumerate(){[#if e.target!=none {[#metadata(none)#label(e.target)]}#(i + 1).#h(.25em)#e.body];parbreak()}
      }
    }else{render-bib(s("bibliography"),size:12pt,leading:10pt,entry-spacing:10pt)}
  }
  if not blind and has(s("acknowledgements")){
    section("post",[后记])
    set text(font:zh-kai+latin-serif)
    s("acknowledgements")
  }
  if not blind{
    set page(margin:(left:36pt,right:36pt,top:56pt,bottom:35pt),header:none,footer:none)
    page[
      #set par(first-line-indent:0pt,justify:false,spacing:6pt)
      #set text(size:10.5pt)
      #let edge=.45pt
      #let signed(x)=align(right,flat(x))
      #block(width:100%,height:742pt,stroke:edge,inset:0pt)[
        #block(width:100%,height:367pt,inset:(top:18pt),above:0pt,below:0pt,
          mid(tx([指导教师评语],z:16pt,f:zh-sans,b:true)))
        #grid(columns:(1fr,1fr),rows:(61pt,),inset:(x:10pt,y:7pt),stroke:(x,y)=>(top:edge,bottom:edge,left:if x==1{edge}else{none}),
          [论文与学生提交检测的论文电子版终稿是否一致#linebreak()#v(4pt)#mid([□ 是　　□ 否])],
          [建议评定成绩：　　　　　　（分数）])
        #block(width:100%,height:72pt,above:0pt,below:0pt,inset:12pt,
          align(center+horizon,signed([指导教师：　　　　#box(width:33pt,line(length:100%,stroke:.4pt))（手写签字）　　　年　　　月　　　日])))
        #line(length:100%,stroke:edge)
        #v(7pt)
        #mid(tx([学院答辩机构意见],z:16pt,f:zh-sans,b:true))
        #v(1fr)
        #pad(x:11pt,bottom:9pt,signed([第　　答辩组主席：　　　　#box(width:32pt,line(length:100%,stroke:.4pt))（签字）　　　年　　　月　　　日]))
      ]
    ]
  }
}
