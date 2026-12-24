#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ("",[],[ ],none)
  let blind=m("is_blind")==true
  let people=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(v=>v!="")}
  let title=m("title")
  let serif=zh-serif+latin-serif
  let tx(x,size:10.5pt,face:serif,bold:false)=text(x,size:size,font:face,weight:if bold{"bold"}else{"regular"})
  let flat(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,flat(x))
  let br()=pagebreak(weak:true)
  let lead=7.5pt
  set document(title:title,author:people)
  set page(paper:"a4",margin:(top:20mm,bottom:20mm,left:30mm,right:20mm),header:none,footer:none)
  set text(font:serif,size:10.5pt,lang:"zh",top-edge:.9em,bottom-edge:-.1em)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:21pt,all:true),justify:true)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page[
      #set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
      #v(105.8pt)
      #mid(tx([北京信息科技大学],size:26pt,face:zh-kai))
      #v(26pt)
      #mid(tx([毕业设计（论文）],size:42pt,face:zh-kai,bold:true))
      #v(96pt)
      #context{
        let fill(x)=block(width:100%,stroke:(bottom:.65pt),inset:(bottom:1.4pt),mid(tx(x,size:14pt)))
        let fields=(([题　　目：],title),([学　　院：],m("college")),([专　　业：],m("major")),([学生姓名：],people.join("、")),([指导老师/督导老师：],m("supervisor")),([起止时间：],if has(m("period")){m("period")}else{[年　月　日至　年　月　日]}))
        let rows=fields.enumerate().map(((i,(k,x)))=>block(width:315pt,
          if i==3{grid(columns:(72pt,1fr,68pt,1fr),align:(left+top,center+top,left+top,center+top),
            tx(k,size:14pt),fill(x),tx([班级/学号],size:14pt),fill(m("class_id")))}
          else{grid(columns:(if i==4{130pt}else{72pt},1fr),align:(left+top,center+top),tx(k,size:14pt),fill(x))}
        ))
        let squeeze=calc.max(0pt,(rows.map(r=>measure(r).height).sum() - 100pt)/6)
        pad(left:89.5pt)[#for row in rows{row;v(calc.max(8pt,24pt - squeeze))}]
      }
    ]
    page[
      #set text(size:12pt)
      #set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:8pt,spacing:8pt)
      #v(45pt)
      #mid(tx([毕业设计（论文）原创性声明],size:18pt,bold:true))
      #v(14pt)
      本人郑重声明：所呈交的毕业设计（论文），题目为《#title》，是本人在导师指导下，进行研究工作所取得的成果。尽我所知，除了文中特别加以标注的内容外，本毕业设计（论文）的研究成果不包含任何他人创作的、已公开发表或者没有公开发表的作品的内容。对本毕业设计（论文）所涉及的研究工作做出贡献的其他个人和集体，均已在文中以明确方式标明并表示了谢意。本毕业设计（论文）原创性声明的法律责任由本人承担。
      #v(25pt)
      #pad(left:198pt)[#flat([作者签名：#linebreak()#h(52pt)年　月　日])]
      #v(75pt)
      #mid(tx([毕业设计（论文）版权授权声明],size:18pt,bold:true))
      #v(14pt)
      本人完全了解北京信息科技大学关于收集、保存、使用本科生毕业设计（论文）的要求，按照学校要求提交毕业设计（论文）的印刷本和电子版本。学校有权保留毕业设计（论文）并向相关机构送交论文的电子版和纸质版，允许论文被查阅和借阅，可以采用影印、缩印或扫描等复制手段保存、汇编毕业设计（论文）。学校有权适当复制、公布论文的全部或部分内容。
      #v(28pt)
      #flat(grid(columns:(1fr,1fr),[指导教师签名：#linebreak()#h(49pt)年　月　日],[作者签名：#linebreak()#h(49pt)年　月　日]))
    ]
  }
  let first=<bistu-first>
  let main=<bistu-main>
  let loc=<bistu-dest>
  let part=<bistu-part>
  let phi(p)={
    let a=query(first).first().location().page()
    let b=query(main).first().location().page()
    if p < b{numbering("I",p - a + 1)}else{str(p - b + 1)}
  }
  let header=context{
    let p=here().page()
    let b=query(main).first().location().page()
    let q=query(part).filter(k=>k.location().page()<=p).at(-1,default:none)
    let label=if p>=b{title}else if q!=none{q.value}else{[]}
    place(top,dy:42.5pt,block(width:100%,stroke:(bottom:.55pt),inset:(bottom:3.5pt),mid(tx(label,size:9pt,bold:p>=b))))
  }
  let footer=context place(bottom,dy:-49.6pt,block(width:100%,mid(tx(phi(here().page()),size:9pt))))
  set page(margin:(top:20mm,bottom:25mm,left:30mm,right:20mm),header:header,footer:footer,header-ascent:0pt,footer-descent:0pt)
  [#metadata(none)<bistu-first>]
  let hn(..a)={let ar=a.pos();if ar.len()==1{numbering("第一章",ar.first())}else{ar.map(str).join(".")}}
  let hi(it)=if it.numbering==none or it.body==[结束语]{[]}else{context [#numbering(hn,..counter(heading).at(it.location()))#h(.7em)]}
  let make-part(l,t)={
    [#metadata(l)<bistu-part>]
    show heading:it=>block(width:100%,sticky:true,flat([#metadata(it.location())<bistu-dest>#t]))
    heading(l,numbering:none)
  }
  if has(s("abstract")){
    v(68pt)
    make-part([摘要],mid(tx([摘　　要],size:16pt,bold:true)))
    v(56pt)
    s("abstract")
    if has(m("keywords")){parbreak();v(8pt);[#tx([关键词：],bold:true)#m("keywords")]}
    br()
  }
  if has(s("abstract-en")){
    set text(font:latin-serif,size:12pt)
    set par(leading:6pt,spacing:6pt,first-line-indent:(amount:24pt,all:true))
    v(56pt)
    make-part([Abstract],mid(tx([Abstract],size:16pt,face:latin-serif,bold:true)))
    v(69pt)
    s("abstract-en")
    if has(m("keywords_en")){parbreak();v(8pt);[#tx([Keywords: ],size:12pt,face:latin-serif,bold:true)#m("keywords_en")]}
    br()
  }
  if m("toc",d:true)!=false{
    [#metadata([目录])<bistu-part>]
    v(42pt)
    mid(tx([目　　录],size:16pt,bold:true))
    v(48pt)
    {
      show outline.entry:e=>context{
        let a=query(loc).find(x=>x.value==e.element.location())
        if a!=none{
          let l=e.element.level
          block(width:100%,above:0pt,below:5pt,flat(link(a.location(),[
            #h((l - 1)*16pt)#tx([#hi(e.element)#e.element.body],size:if l==1{12pt}else{10.5pt},bold:l==1)
            #h(4pt)#box(width:1fr,repeat([.],gap:1pt))#h(4pt)#phi(a.location().page())
          ])))
        }
      }
      outline(title:none,depth:2)
    }
    br()
  }
  [#metadata(none)<bistu-main>]
  v(16pt,weak:false)
  set footnote.entry(clearance:10mm)
  set heading(numbering:hn)
  show heading:it=>block(width:100%,sticky:true,above:lead,below:lead,flat([
    #metadata(it.location())<bistu-dest>
    #let c=tx([#hi(it)#it.body],size:if it.level==1{16pt}else if it.level==2{12pt}else{10.5pt},bold:true)
    #if it.level==1{mid(c)}else{c}
  ]))
  show figure:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right+horizon)
  s("body")
  if has(s("bibliography")){
    heading([参考文献],numbering:none)
    render-bib(s("bibliography"),size:10.5pt,leading:lead,entry-spacing:lead)
  }
}
