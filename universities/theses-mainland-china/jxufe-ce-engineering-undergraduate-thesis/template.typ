#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let m(k,default:"")={let x=meta.at(k,default:default);if x==none{default}else{x}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in ([],[ ],none,"")
  let blind=m("is_blind")==true
  let names=if blind{()}else{m("authors",default:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}
  let title=m("title")
  let en=m("title_en")
  let h-doc=[江西财经大学高等学历继续教育本科毕业论文]
  let zh-lab=[摘#h(2em)要]
  let en-lab=[Abstract]
  let margins=(left:40mm,right:30mm,top:30mm,bottom:27mm)
  let body-leading=10pt
  let br()=pagebreak(weak:true)
  let clear(x)={set par(first-line-indent:0pt,justify:false);x}
  let mid(x)=align(center,clear(x))
  let cn(x,size:12pt,weight:"regular",font:zh-serif)=text(x,size:size,font:font+latin-serif,weight:weight)
  let h1(x)=cn(x,size:15pt,font:zh-sans,weight:"regular")
  let mark(l)=[#metadata(none)#l]
  let z=<jxufe-cnsum>
  let e=<jxufe-ensum>
  let fm=<jxufe-first>
  let bm=<jxufe-main>
  let indent=2em
  set document(title:title,author:names)
  set text(size:12pt,font:latin-serif+zh-serif,lang:"zh",top-edge:0.9em,bottom-edge:-0.1em)
  set par(leading:body-leading,spacing:body-leading,first-line-indent:(amount:indent,all:true),justify:true)
  set page(paper:"a4",margin:margins,header:none,footer:none)
  show raw.where(block:true):oni-raw-block
  if not blind{
    page(margin:(..margins,top:222pt,bottom:75pt))[
      #set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
      #place(top+left,dy:-137pt,image("jxufe-cover-mark.jpg",width:190pt,height:32.65pt,fit:"stretch",alt:"江西财经大学校名及校徽"))
      #mid([#set par(leading:45.5pt,spacing:45.5pt)
        #text([高等学历继续教育#parbreak()本科毕业论文],font:zh-sans,size:36pt,tracking:5pt)
      ])
      #v(51pt)
      #let b=.5pt
      #let tx(x,z:14pt)=cn(x,size:z,font:zh-sans)
      #let val(x,span:1,z:14pt)=table.cell(colspan:span,stroke:(bottom:b),tx(x,z:z))
      #table(columns:(85pt,1fr),stroke:none,align:(left+horizon,left+horizon),inset:(x:7pt,y:7pt),
        tx([题　目：],z:15pt),val(title,z:15pt))
      #v(1fr)
      #table(columns:(70.9pt,127.55pt,70.9pt,1fr),stroke:none,align:(left+horizon,left+horizon,left+horizon,left+horizon),inset:(x:7pt,y:9pt),
        tx([教 学 点]),val(m("teaching_center"),span:3),
        tx([专　业]),val(m("major")),tx([层　次]),val(m("degree_level")),
        tx([学生姓名]),val(names.join("、")),tx([学　号]),val(str(m("student_id"))),
        tx([指导老师]),val(m("supervisor"),span:3))
      #v(30pt)
      #mid(tx(if has(m("completion_date")){m("completion_date")}else{[　　年　月]}))
    ]
    page[
      #v(18pt)
      #mid(cn([原创性声明],size:18pt,weight:"bold"))
      #v(35pt)
      #set par(leading:53.2pt,spacing:53.2pt,first-line-indent:(amount:24pt,all:true))
      本人声明所呈交的论文是我个人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写的研究成果，也不包含为获得江西财经大学或其他教育机构的学位或证书所使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。
    ]
  }
  let phase(p)=context{
    let front=query(fm).first().location().page()
    let body=query(bm).first().location().page()
    if p >= body{str(p - body + 1)}else if p >= front{numbering("I",p - front + 1)}else{""}
  }
  set page(header-ascent:0pt,footer-descent:0pt,
    header:context{
      if here().page()>=query(bm).first().location().page(){
        place(top,dy:63pt,block(width:100%,mid(cn(h-doc,size:10.5pt))))
        place(top+left,dy:77.5pt,line(length:100%,stroke:.5pt))
      }
    },
    footer:place(bottom,dy:-58pt,context{block(width:100%,mid(text(phase(here().page()),font:latin-serif,size:9pt)))})
  )
  mark(fm)
  let abs(k,l,label,key,anchor,english:false)={
    if has(s(k)){
      mark(anchor)
      if not english{v(12pt)}else{v(6pt)}
      mid(if english{text(l,font:latin-serif,size:15pt)}else{h1(l)})
      v(9pt)
      {
        set text(font:if english{latin-serif}else{zh-kai})
        s(k)
      }
      let kw=m(key)
      if has(kw){
        let sep=if english{"; "}else{"；"}
        let words=kw.replace(regex("[,，;；]\s*"),sep)
        v(8pt)
        clear([#cn(label,font:zh-sans,weight:"regular") #text(words,font:if english{latin-serif}else{zh-kai})])
      }
      br()
    }
  }
  abs("abstract",zh-lab,[【关键词】],"keywords",z)
  abs("abstract-en",en-lab,[【Key words】],"keywords_en",e,english:true)
  let folio(loc)={
    let p=loc.page()
    let f=query(fm).first().location().page()
    let b=query(bm).first().location().page()
    if p >= b{str(p - b + 1)}else{numbering("I",p - f + 1)}
  }
  let toc-entry(loc,content,inset:0pt)=clear(link(loc,[#h(inset)#content#h(4pt)#box(width:1fr,repeat([.],gap:0.8pt))#h(4pt)#folio(loc)]))
  let toc-line(loc,content,inset:0pt)=block(width:100%,above:0pt,below:0pt,
    grid(columns:(1fr,0pt),align:(left+horizon,horizon),
      clear(link(loc,[#h(inset)#content#h(4pt)#box(width:1fr,repeat([.],gap:0.8pt))#h(4pt)#folio(loc)])),box(width:0pt,height:32.6pt)))
  let china(..nums)=nums.pos().map(str).join(".")
  {
    v(12pt)
    mid(h1([目#h(2em)录]))
    v(5.3pt)
    {
      show outline.entry:it=>context{
        set text(top-edge:12pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,justify:false,leading:32.6pt - 12pt,spacing:32.6pt - 12pt)
        let hd=it.element
        let loc=hd.location()
        let printed=query(<jxufe-heading-position>).find(m=>m.value.source==loc)
        let dest=if printed==none{loc}else{printed.location()}
        let prefix=if hd.numbering==none{[]}else{numbering(hd.numbering,..counter(heading).at(loc))+h(5pt)}
        toc-entry(dest,cn([#prefix#hd.body],size:if hd.level==1{14pt}else{12pt},weight:if hd.level==1{"bold"}else{"regular"}),inset:(hd.level - 1)*24pt)
      }
      outline(title:none,depth:if m("toc_third",default:true)==true{3}else{2})
    }
    br()
  }
  mark(bm)
  let hdnum(it)=if it.numbering==none{[]}else{context numbering(it.numbering,..counter(heading).at(it.location()))+h(7pt)}
  set heading(numbering:china)
  show heading:it=>{
    if it.level==1{
      block(width:100%,sticky:true,above:if it.numbering==none{0pt}else{12pt},below:12pt,(if it.numbering==none{mid}else{clear})(cn([
        #context [#metadata((source:it.location(),idx:counter(heading).at(it.location()).first()))<jxufe-heading-position>]
        #hdnum(it)#it.body
      ],size:15pt,weight:"bold")))
    }else{
      block(width:100%,sticky:true,above:body-leading,below:0pt,clear(cn([#hdnum(it)#it.body],size:if it.level==2{14pt}else{12pt},weight:"bold")))
    }
  }
  let position-before(a,b) = a.page < b.page or (a.page==b.page and a.y < b.y)
  let c-no(sel,n,sep:".")={
    let pos=here().position()
    let chap=query(<jxufe-heading-position>).filter(h=>h.value.idx > 0 and position-before(h.location().position(),pos)).at(-1,default:none)
    let cn=if chap==none{1}else{chap.value.idx}
    let base=if chap==none{0}else{query(sel).filter(e=>position-before(e.location().position(),chap.location().position())).len()}
    [#cn#sep#(n - base)]
  }
  let eq=math.equation.where(block:true)
  let tab=figure.where(kind:table)
  let pic=figure.where(kind:image)
  show figure:set align(center)
  show figure.where(kind:table):set figure(numbering:n=>c-no(tab,n),supplement:[表])
  show figure.where(kind:image):set figure(numbering:n=>c-no(pic,n,sep:"-"),supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(size:10.5pt,weight:"bold")
  show figure.caption.where(kind:table):set text(size:12pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set table(align:center+horizon,stroke:(x,y)=>(top:if y==0{1.1pt},bottom:if y==0{0.6pt}))
  show table:t=>block(breakable:true,stroke:(bottom:1.1pt),t)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set math.equation(numbering:n=>[(#c-no(eq,n))],number-align:right+horizon)
  if has(title){v(10.7pt);mid(cn(title,size:16pt,weight:"bold"));v(34pt)}
  s("body")
  let part(l,x)={br();heading(numbering:none,l);x}
  if has(s("bibliography")){part([参考文献],render-bib(s("bibliography"),size:10.5pt,leading:7.5pt,entry-spacing:7.5pt))}
  if has(s("appendix")){
    let divider=counter("jxufe-app-part")
    let loc-tag=<jxufe-appendix-boundary>
    divider.update(0)
    br()
    heading(numbering:none,[附录])
    let append-number(n,sel,sep:".")={
      let pos=here().position()
      let a=query(loc-tag).filter(m=>position-before(m.location().position(),pos)).at(-1,default:none)
      let entry=if a==none{query(heading).find(h=>h.body==[附录])}else{a}
      let base=if entry==none{0}else{query(sel).filter(e=>position-before(e.location().position(),entry.location().position())).len()}
      let part=if a==none{1}else{a.value}
      [附#part#sep#(n - base)]
    }
    show figure.where(kind:table):set figure(numbering:n=>append-number(n,tab))
    show figure.where(kind:image):set figure(numbering:n=>append-number(n,pic,sep:"-"))
    set math.equation(numbering:n=>[(#append-number(n,eq))],number-align:right+horizon)
    set heading(numbering:none,outlined:false)
    show heading:it=>{
      if it.level <= 2{
        divider.step()
        context{
          let i=divider.get().first()
          [#metadata(i)#loc-tag]
          block(width:100%,sticky:true,above:12pt,below:6pt,clear(cn([附录#(i)　#it.body],weight:"bold")))
        }
      }else{block(width:100%,sticky:true,above:8pt,clear(cn(it.body,weight:"bold")))}
    }
    s("appendix")
  }
  if not blind and has(s("acknowledgements")){part([致谢],s("acknowledgements"))}
}
