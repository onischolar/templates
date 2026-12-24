#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let v=meta.at(k,default:d);if v==none{d}else{v}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,[],[ ],"")
  let blind=m("is_blind")==true
  let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
  let title=m("title")
  let en=m("title_en")
  let lead=9.6pt
  let margins=(left:30mm,right:25mm,top:32mm,bottom:30mm)
  let area=ascii=>latin-serif+ascii
  let tx(x,size:12pt,font:zh-serif,weight:"regular")=text(x,font:area(font),size:size,weight:weight)
  let kai(x)=text(x,font:zh-kai,size:15pt)
  let head(x,size:15pt)=text(x,font:zh-sans,size:size,weight:"bold")
  let plain(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,plain(x))
  let br()=pagebreak(weak:true)
  set document(title:title,author:names)
  set text(font:latin-serif+zh-serif,lang:"zh",size:12pt,top-edge:.9em,bottom-edge:-.1em)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:2em,all:true),justify:true)
  set page(paper:"a4",margin:margins,header:none,footer:none)
  show raw.where(block:true):oni-raw-block
  let design=m("document_type",d:"thesis")=="design"
  let cell(x)=block(width:100%,stroke:(bottom:.5pt),plain(x),inset:(bottom:2pt))
  let boxcell(label,value)=block(width:100%,stroke:.5pt,inset:6pt,above:0pt,below:0pt)[#kai(label)#v(2pt)#plain(kai(str(value).clusters().join("\u{200b}")))]
  if not blind{
    page(margin:(left:78pt,right:78pt,top:105pt,bottom:95pt),context {
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
      let cover-body(reduction:0pt,flex:false)=[

      #pad(left:11pt,right:18pt)[
        #grid(columns:(114pt,1fr,103pt),align:top,
          boxcell([学号：],m("student_id")),[],
          boxcell([成绩：],m("grade")))
      ]
      #v(calc.max(8pt,24pt - reduction*.16))
      #mid(text([苏州科技大学],font:zh-sans,size:37pt))
      #v(calc.max(8pt,39pt - reduction*.30))
      #mid(text([毕业设计（论文）],font:zh-serif,size:35pt,tracking:3pt))
      #v(calc.max(12pt,55pt - reduction*.42))
      #grid(columns:(56pt,1fr),align:(left+top,center+top),kai([题　目]),cell(mid(kai(title))))
      #v(17pt)
      #line(length:100%,stroke:.5pt)
      #if flex{v(1fr)}
      #mid(kai([性　质：毕业设计#if design{[☑]}else{[□]}　　　毕业论文#if design{[□]}else{[☑]}]))
      #v(calc.max(8pt,21pt - reduction*.12))
      #pad(left:79pt,right:86pt)[
        #for (i,(k,value)) in (([院　　系：],m("department",d:"数学科学学院")),([专　　业：],m("major")),([年　　级：],m("cohort")),([姓　　名：],names.join("、")),([指导教师：],m("supervisor"))).enumerate(){
          grid(columns:(79pt,1fr),align:(left+horizon,center+horizon),tx(k,size:15pt),cell(mid(tx(value,size:15pt))))
          if i < 4 {v(7pt)}
        }
        #v(5pt)
        #pad(left:79pt)[#cell([#str(m("supervisor_secondary"))])]
      ]
      #if flex{v(1fr)}
      #mid(tx([#if has(m("completion_year")){m("completion_year")}else{[二〇　　]}年],size:16pt))
      ]
      let overflow=calc.max(0pt,measure(block(width:439.28pt,cover-body())).height - 638pt)
      cover-body(reduction:overflow,flex:true)
    })
  }
  let front=<usts-front>
  let body=<usts-body>
  let hp=<usts-hpos>
  let folio(p)={
    let f=query(front).first().location().page()
    let b=query(body).first().location().page()
    if p>=b{str(p - b + 1)}else if p>=f{numbering("I",p - f + 1)}else{""}
  }
  let hdr=[苏州科技大学本科毕业设计（论文）]
  set page(header-ascent:0pt,footer-descent:0pt,
    header:place(top,dy:46pt,block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),mid(tx(hdr,size:10.5pt)))),
    footer:place(bottom,dy:-54pt,context block(width:100%,mid(tx(folio(here().page()),size:10.5pt)))))
  [#metadata(none)<usts-front>]
  let abs(k,key,l,t,eng:false)=if has(s(k)){
    v(36pt)
    mid(if eng{tx(t,font:latin-serif,size:18pt,weight:"bold")}else{head(t,size:18pt)})
    v(53pt)
    mid(if eng{tx(l,font:latin-serif,size:16pt,weight:"bold")}else{head(l,size:16pt)})
    v(46pt)
    {if eng{set text(font:latin-serif);s(k)}else{s(k)}}
    if has(m(key)){
      v(39pt)
      let lbl=if eng{tx([Keywords],font:latin-serif,weight:"bold")}else{head([关键词],size:12pt)}
      pad(left:24pt,plain([#lbl#h(1em)#m(key).replace(regex("[,，;；]\\s*"),if eng{"; "}else{"；"})]))
    }
    br()
  }
  abs("abstract","keywords",[摘　要],title)
  abs("abstract-en","keywords_en",[Abstract],en,eng:true)
  let nf(..n)={
    let a=n.pos()
    if a.len()==1{[第 #(a.first()) 章]}
    else if a.len() <= 3{a.map(str).join(".")}
    else if a.len()==4{numbering("(1)",a.last())}
    else{numbering("a.",a.last())}
  }
  let head-no(it)=if it.numbering==none{[]}else{context {
    numbering(nf,..counter(heading).at(it.location()))+h(.7em)
  }}
  if m("toc",d:true)!=false{
    mid(head([目　录]))
    v(43pt)
    {
      show outline.entry:it=>context{
        let hd=it.element
        let app=query(<usts-appos>).find(x=>x.value.source==hd.location())
        let now=query(hp).find(x=>x.value.source==hd.location())
        let dest=if app==none{now}else{app}
        let dest=if dest==none{hd.location()}else{dest.location()}
        let lbl=if app==none{[ #head-no(hd)#hd.body]}else{[附录 #numbering("A",app.value.idx)　#hd.body]}
        block(width:100%,above:0pt,below:8.5pt,plain(link(dest,[
          #h((hd.level - 1)*18pt)
          #(if hd.level==1{head(lbl,size:10.5pt)}else{tx(lbl,size:10.5pt)})
          #h(4pt)#box(width:1fr,repeat([.],gap:1pt))#h(4pt)#folio(dest.page())
        ])))
      }
      outline(title:none,depth:3)
    }
    br()
  }
  [#metadata(none)<usts-body>]
  set heading(numbering:nf)
  show heading:it=>{
    let n=it.level
    if n==1 {
      if it.numbering!=none{context{if counter(heading).at(it.location()).first() > 1{br()}}}
      block(width:100%,sticky:true,above:0pt,below:25pt,mid(head([
        #context[#metadata((source:it.location(),idx:if it.numbering==none{0}else{counter(heading).at(it.location()).first()}))<usts-hpos>]
        #head-no(it)#it.body
      ])))
    }else{
      block(width:100%,sticky:true,above:lead+9pt,below:lead+3pt,
        plain(head([#head-no(it)#it.body],size:if n==2{14pt}else{12pt})))
    }
  }
  let tab=figure.where(kind:table)
  let pic=figure.where(kind:image)
  let eq=math.equation.where(block:true)
  let before(a,b)=a.page < b.page or (a.page==b.page and (a.y < b.y or (a.y==b.y and a.x < b.x)))
  let local-num(sel,n,pos)={
    let h=query(hp).filter(o=>o.value.idx > 0 and before(o.location().position(),pos)).at(-1,default:none)
    let idx=if h==none{1}else{h.value.idx}
    let base=if h==none{0}else{query(sel).filter(o=>before(o.location().position(),h.location().position())).len()}
    [#(idx).#(n - base)]
  }
  show figure:set align(center)
  show figure.where(kind:table):set figure(numbering:n=>local-num(tab,n,here().position()),supplement:[表])
  show figure.where(kind:image):set figure(numbering:n=>local-num(pic,n,here().position()),supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:latin-serif+zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:n=>[(#local-num(eq,n,here().position()))],number-align:right+horizon)
  set table(stroke:(x,y)=>(top:if y==0{1pt}else{none},bottom:if y==0{.6pt}else{none}),align:center+horizon)
  let wrapped=(x,y)=>none
  show table:t=>if t.stroke==wrapped{t}else{context{
    let start=here().position()
    let old=t.children.find(x=>x.func()==table.header)
    if old==none{block(breakable:true,stroke:(bottom:1pt),t)}else{
      let later=context{
        if here().page() > start.page{
          let f=query(tab).filter(u=>not before(start,u.location().position())).at(-1,default:none)
          if f!=none{
            let pos=f.location().position()
            let n=counter(tab).at(f.location()).first()
            block(above:0pt,below:0pt,inset:(bottom:3pt),width:100%,align(right,plain(tx([续表 #local-num(tab,n,pos)],size:10.5pt))))
          }
        }
      }
      let hd=table.header(table.cell(colspan:t.columns.len(),inset:(x:1pt,y:0pt),stroke:none,later),table.hline(stroke:1pt),..old.children,table.hline(stroke:.6pt),repeat:true)
      table(columns:t.columns,align:t.align,inset:t.inset,stroke:wrapped,..t.children.map(x=>if x==old{hd}else{x}),table.hline(stroke:1pt))
    }
  }}
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  let endkey="usts-note-ref-"
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show footnote.entry:it=>none
  show footnote:note=>context{
    let i=query(footnote).position(x=>x.location()==note.location())
    if i!=none{link(label(endkey+str(i+1)),super(str(i+1)))}
  }
  s("body")
  let part(l,x)={br();heading(numbering:none,l);x}
  if not blind and has(s("acknowledgements")){part([致　谢],s("acknowledgements"))}
  if has(s("bibliography")){part([参考文献],render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead))}
  if has(s("appendix")){
    br()
    let ap=counter("usts-ap")
    show heading.where(level:1):it=>{
      context{if ap.get().first() > 0{br()}}
      ap.step()
      block(width:100%,sticky:true,above:0pt,below:20pt,mid(head(context [#metadata((source:it.location(),idx:ap.get().first()))<usts-appos>附录 #numbering("A",ap.get().first())　#it.body])))
    }
    set heading(numbering:none)
    let doc=s("appendix")
    let xs=if doc.func()==[].func(){doc.children}else{(doc,)}
    let k=xs.position(x=>x.func()==heading and x.at("depth",default:x.at("level",default:1))==1)
    if k==none{heading([]);xs.join()}
    else if k>0{let pre=xs.slice(0,k);((xs.at(k),)+pre+xs.slice(k+1)).join()}
    else{xs.join()}
  }
  context{
    let notes=query(footnote)
    if notes.len() > 0{
      br()
      mid(head([注释]))
      v(16pt)
      for (i,n) in notes.enumerate(){
        plain(block(width:100%)[#metadata(none)#label(endkey+str(i+1))#link(n.location(),str(i+1)+".")#h(.6em)#n.body])
      }
    }
  }
}
