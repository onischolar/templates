#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let sheet=(paper:"a4",margin:30mm)
  let leaf(c)=page(..sheet,numbering:none,header:none,footer:none,c)
  let br()=pagebreak(weak:true)
  let recto()=pagebreak(to:"odd",weak:true)
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let private(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let root(it)=it.func()==heading and it.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let centred(c,size:22pt,font:zh-serif,weight:"bold")=align(center,{
    set par(first-line-indent:0pt,justify:false,spacing:0pt,leading:size / 2)
    text(c,size:size,font:font,weight:weight)
  })
  let folio(n)=align(center,text(str(n),font:latin-serif,size:9pt))
  let is-there(k)=k in slots and slots.at(k)!=[]
  let section(title,outlined:true,before:54pt,after:36pt,font:zh-serif)={
    show heading:it=>block(width:100%,sticky:true,above:before,below:after,centred(it.body,font:font))
    heading(title,numbering:none,outlined:outlined)
  }
  let numbering-head(..nums)={
    let a=nums.pos();let n=a.len()
    if n==1{[#a.first()．#h(.4em)]}
    else if n==2{[#numbering("1.1",..a)#h(.5em)]}
    else if n==3{[#numbering("1.1.1.",..a)#h(.5em)]}
    else if n==4{[（#a.last()）#h(.5em)]}
    else{[(#a.last())#h(.5em)]}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,justify:true,spacing:6pt)
  leaf({
    v(15mm);centred([本科毕业论文（设计）],size:36pt);v(5mm)
    align(center,image("school-logo.jpeg",width:112mm));v(1fr)
    let fields=(([论文题目：],meta.title),([所在学院：],private("college")),
      ([专　　业：],private("major")),([学生姓名：],names.join("、")),
      ([学　　号：],private("student_id")),([年　　级：],private("entrance_year")),([指导教师：],private("supervisor")))
    let val(v)=block(width:100%,stroke:(bottom:.55pt),inset:(left:2pt,right:2pt,bottom:3pt),centred(v,size:16pt,font:zh-fangsong,weight:"regular"))
    align(center,block(width:94%,grid(columns:(90pt,1fr),row-gutter:11pt,align:left+top,
      ..fields.map(((k,v))=>(text(k,size:16pt,font:zh-fangsong),val(v))).flatten())))
    v(1fr);if g("date")!=""{centred(g("date"),size:16pt,font:zh-fangsong,weight:"regular")};v(12mm)
  })
  if not blind{
    leaf({
      v(15mm);centred([西南财经大学],size:18pt);v(8pt)
      centred([本科毕业论文原创性及知识产权声明],size:18pt);v(22pt)
      [本人郑重声明：所呈交的毕业论文是本人在导师的指导下取得的成果，论文写作严格遵循学术规范。对本论文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。因本毕业论文引起的法律结果完全由本人承担。]
      par([本毕业论文成果归西南财经大学所有。]);v(10pt);par([特此声明])
      v(34pt);align(right,{
        set par(first-line-indent:0pt,justify:false)
        grid(columns:(119pt,126pt),align:left,row-gutter:12pt,
          [毕业论文作者签名：],[（必须手写）],[作者专业：],[（手写）],
          [作者学号：],[（手写）],[],[　　　年　　月　　日])
      })
    })
  }
  let front-footer=context{
    let a=query(<swufe-zh-start>).at(0,default:none)
    let z=query(<swufe-zh-end>).at(0,default:none)
    let b=query(<swufe-en-start>).at(0,default:none)
    let e=query(<swufe-en-end>).at(0,default:none)
    let p=here().page()
    for (first,last) in ((a,z),(b,e)){
      if first!=none and last!=none and first.location().page()<=p and p<=last.location().page(){folio(p - first.location().page()+1)}
    }
  }
  set page(..sheet,numbering:none,header:none,footer:front-footer)
  let keys(xs,font,d)=if xs.len()>0{
    block(above:14pt,{
      set par(first-line-indent:(amount:2em,all:true),justify:false)
      text([#d#xs.join("；")],font:font,weight:"bold")
    })
  }
  if is-there("abstract"){
    recto();[ #metadata(none)<swufe-zh-start> ]
    section([摘要],outlined:false,before:0pt,after:24pt)
    slots.abstract;keys(meta.keywords_list,zh-serif,[关键词：])
    [ #metadata(none)<swufe-zh-end> ]
  }
  if is-there("abstract-en"){
    recto();[ #metadata(none)<swufe-en-start> ]
    {set text(font:latin-serif)
    section([Abstract],outlined:false,before:0pt,after:24pt,font:latin-serif)
    slots.at("abstract-en");keys(meta.keywords_en_list,latin-serif,[Keywords: ])}
    [ #metadata(none)<swufe-en-end> ]
  }
  set heading(numbering:numbering-head)
  let body=nodes(slots.body)
  if body.any(root){
    br();centred([目录]);v(36pt)
    show outline.entry:it=>block(above:6pt,below:0pt,{
      set text(size:12pt,weight:if it.level==1{"bold"}else{"regular"})
      set par(first-line-indent:0pt,justify:false,leading:6pt)
      link(it.element.location(),it.indented(it.prefix(),[
        #it.body()#h(.4em)#box(width:1fr,it.fill)#h(.4em)#context counter(page).at(it.element.location()).first()
      ]))
    })
    outline(title:none,indent:1em)
    recto()
  }else if is-there("abstract") or is-there("abstract-en"){recto()}else{br()}
  set page(..sheet,numbering:none,header:none,footer:context folio(counter(page).get().first()))
  counter(page).update(1)
  show heading:it=>{
    let k=it.level
    set text(font:if k==1{zh-serif}else{zh-sans},size:if k==1{22pt}else if k==2{15pt}else{12pt},weight:if k==1{"bold"}else{"regular"})
    set par(first-line-indent:0pt,justify:false,leading:if k==1{11pt}else if k==2{7.5pt}else{6pt},spacing:0pt)
    align(if k==1{center}else{left},block(sticky:true,above:if k==1{54pt}else{18pt},below:if k==1{36pt}else{18pt},it))
  }
  set figure.caption(separator:h(.55em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-sans,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:0pt,spacing:9pt)
  set table(align:center+horizon,stroke:none,inset:(x:4pt,y:4pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,spacing:0pt,leading:0pt)
  show figure.where(kind:table):f=>{
    show figure.caption.where(kind:table):none
    show table:it=>{
      let hdr=it.children.at(0,default:none)
      if hdr!=none and hdr.func()==table.header and not it.children.any(x=>x.func()==table.hline){
        let n=hdr.children.len()
        let title=if f.caption==none{()}else{(table.cell(colspan:n,inset:(top:4pt,bottom:5pt,left:0pt,right:0pt),context {
          {
            set par(first-line-indent:0pt,leading:0pt,justify:false,spacing:0pt)
            text([表#numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))#h(.55em)#f.caption.body],font:zh-sans,size:10.5pt,weight:"bold")
          }
        }),)}
        table(columns:(1fr,)*n,table.header(..title,table.hline(stroke:1pt),..hdr.children,table.hline(stroke:.6pt)),
          ..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    block(breakable:true,above:9pt,below:9pt,f)
  }
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  set footnote(numbering:i=>context {
    let refs=query(footnote);let a=refs.at(i - 1,default:none)
    if a==none{"1"}else{str(refs.slice(0,i).filter(q=>q.location().page()==a.location().page()).len())}
  })
  let layout(seq,appendix:false)={
    let chapter=0
    for x in seq{
      if root(x){
        chapter+=1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      let ch=calc.max(1,chapter)
      set figure(numbering:i=>numbering(if appendix{"A-1"}else{"1-1"},ch,i))
      set math.equation(numbering:i=>[(#numbering(if appendix{"A-1"}else{"1-1"},ch,i))])
      if appendix and root(x){
        let h=heading([附录 #numbering("A",ch)　#x.body],numbering:none)
        let l=x.at("label",default:none)
        if l==none{h}else{[#h#l]}
      }else{x}
    }
  }
  layout(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    br();section([参考文献]);render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt,hanging-indent:2em)
  }
  if is-there("appendix"){
    br();let xs=nodes(slots.appendix)
    if not xs.any(root){section([附录 A])}
    layout(xs,appendix:true)
  }
  if not blind and is-there("acknowledgements"){
    br();section([致谢]);slots.acknowledgements
  }
  if not blind{
    leaf(align(center+horizon,image("back-cover.png",width:100%,height:92%,fit:"contain")))
  }
}
