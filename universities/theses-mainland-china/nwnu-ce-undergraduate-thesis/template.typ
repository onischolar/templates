#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],[ ])
  let m(k,d:"")={let v=meta.at(k,default:d); if v==none{d}else{v}}
  let s(k)=slots.at(k,default:[])
  let blind=m("is_blind")==true
  let names=if blind{()}else{m("authors",d:()).map(x=>x.at("name",default:"")).filter(has)}
  let p=(top:72pt,bottom:72pt,left:89.85pt,right:89.85pt)
  let lead=11.4pt
  let clear(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,clear(x))
  let t(x,f:zh-serif,z:12pt,w:"regular")=text(x,font:f+latin-serif,size:z,weight:w)
  let br()=pagebreak(weak:true)
  set document(title:m("title"),author:names)
  set page(paper:"a4",margin:p,header:none,footer:none)
  set text(size:12pt,font:latin-serif+zh-serif,lang:"zh",top-edge:.9em,bottom-edge:-.1em)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:2em,all:true),justify:true)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page(margin:(..p,top:103.2pt,bottom:105pt))[
      #set par(first-line-indent:0pt,justify:false,spacing:0pt,leading:3pt)
      #mid(image("nwnu-wordmark.svg",width:82.55mm))
      #v(47.5pt)
      #mid(t([高等学历继续教育本科毕业论文（设计）],f:zh-sans,z:22pt))
      #v(1fr)
      #let fields=(
        ([教 学 点：],m("teaching_center"),91pt),
        ([专　　业：],m("major"),91pt),
        ([学　　号：],m("student_id"),91pt),
        ([学生姓名：],names.join("、"),91pt),
        ([指导教师：],m("supervisor"),91pt),
        ([论文（设计）题目：],m("title"),153pt)
      )
      #pad(left:21.1pt)[
        #for (label,val,width) in fields{
          grid(columns:(width,1fr),gutter:4pt,align:left+top,t(label,f:zh-sans,z:16pt,w:"bold"),if has(val){t(val,z:16pt)}else{[]})
          v(15.2pt)
        }
      ]
      #v(54pt)
      #mid(t(if has(m("completion_date")){m("completion_date")}else{[　年　　月　　日]},f:zh-sans,z:16pt,w:"bold"))
    ]
  }
  let front=<nwnu-toc>
  let zh=<nwnu-abs-zh>
  let en=<nwnu-abs-en>
  let main=<nwnu-main>
  let mark(x)=[#metadata(none)#x]
  let first(q)=query(q).at(0,default:none)
  let locnum(pos)={
    let q=first(main)
    let a=first(front)
    if q!=none and pos>=q.location().page(){str(pos - q.location().page()+1)}
    else if a!=none{
      let stop=(()+query(zh)+query(en)+query(main)).sorted(key:e=>e.location().page()).at(0,default:none)
      if pos>=a.location().page() and (stop==none or pos < stop.location().page()){numbering("I",pos - a.location().page()+1)}else{""}
    }else{""}
  }
  set page(footer:place(bottom,dy:-44pt,context{block(width:100%,mid(t(locnum(here().page()),f:latin-serif,z:10.5pt)))}),footer-descent:0pt)
  let enum-head(..n)={
    let v=n.pos().last()
    if n.pos().len()==1{[#numbering("一",v)、]}
    else if n.pos().len()==2{[（#numbering("一",v)）]}
    else if n.pos().len()==3{[#(v).]}
    else{[#v）]}
  }
  let entry-label(el)=if el.numbering==none {[]}else{context numbering(el.numbering,..counter(heading).at(el.location()))}
  if m("toc",d:true)!=false{
    mark(front)
    mid(t([目　录],z:15pt,w:"bold"))
    v(19pt)
    {
      show outline.entry:r=>context{
        let el=r.element
        let version=el.location()
        let hit=query(<nwnu-heading-real>).find(x=>x.value==version)
        let dest=if hit==none{version}else{hit.location()}
        let prefix=entry-label(el)
        block(width:100%,above:0pt,below:0pt,clear(link(dest,[
          #h((el.level - 1)*12pt)#prefix#el.body#h(5pt)#box(width:1fr,repeat([·],gap:1pt))#h(5pt)#locnum(dest.page())
        ])))
      }
      outline(title:none,depth:3)
    }
    br()
  }
  let summary(tag,k,kword,title,keywords,english:false)=if has(s(k)){
    mark(tag)
    {
      let f=if english{latin-serif}else{zh-serif}
      set text(size:10.5pt,font:f+latin-serif)
      set par(leading:10pt,spacing:10pt,first-line-indent:(amount:2em,all:true),justify:true)
      [#t(title,f:f,z:10.5pt,w:"bold")#s(k)]
      if has(m(kword)){
        parbreak()
        let words=m(kword).replace(regex("[,，;；]\s*"),if english{"; "}else{"；"})
        [#t(keywords,f:f,z:10.5pt,w:"bold")#words]
      }
    }
    br()
  }
  summary(zh,"abstract","keywords",[内容摘要：],[关键字：])
  summary(en,"abstract-en","keywords_en",[Abstract: ],[Keywords: ],english:true)
  mark(main)
  if has(m("title")){mid(t(m("title"),f:zh-sans,z:15pt));v(15pt)}
  set heading(numbering:enum-head)
  show heading:el=>block(width:100%,sticky:true,above:lead,below:0pt,clear(t([
    #context [#metadata(el.location())<nwnu-heading-real>]
    #entry-label(el)#el.body
  ],f:zh-sans)))
  show figure:set align(center)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set text(size:10.5pt)
  set table(align:center+horizon,inset:(x:5pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,justify:false)
  set math.equation(number-align:right+horizon)
  s("body")
  if has(s("appendix")){br();set heading(numbering:none,outlined:false);heading([附录]);s("appendix")}
  if has(s("bibliography")){
    br()
    let title-refs=heading(numbering:none,[参考文献])
    {
      show heading:el=>block(width:100%,sticky:true,above:0pt,below:11.4pt,clear(t([
        #context [#metadata(el.location())<nwnu-heading-real>]
        #el.body
      ],w:"bold")))
      title-refs
    }
    render-bib(s("bibliography"),size:9pt,leading:8.55pt,entry-spacing:8.55pt)
  }
  if not blind and has(s("acknowledgements")){br();heading(numbering:none,[致谢]);s("acknowledgements")}
}
