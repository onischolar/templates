#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let p(k)=if blind{""}else{g(k)}
  let q(k)=slots.at(k,default:[])
  let face=latin-serif+zh-serif
  let hei=zh-strong
  let kai=zh-kai
  let fa=zh-fangsong
  let sheet=(paper:"jis-b5",margin:(left:25mm,right:20mm,top:25mm,bottom:20mm),header:none,footer:none,numbering:none)
  let paint(c,n:12pt,f:face,w:"regular",l:16pt,i:0pt)={
    set text(font:f,size:n,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(leading:l - n,spacing:l - n,first-line-indent:i,justify:false)
    c
  }
  let ce(c,..a)=align(center,paint(c,..a))
  let np()=pagebreak(weak:true)
  let leaf(c)=page(..sheet,c)
  let blank(v)=if v==""{[]}else{v}
  let line-field(c,n:55mm)=block(width:n,stroke:(bottom:.5pt),below:0pt,inset:(bottom:2pt),paint(c,n:14pt,l:19pt))
  let form-fields(rows,w:112mm,gap:13pt)=align(center,grid(columns:(auto,w),align:(left+bottom,left+bottom),
    column-gutter:5mm,row-gutter:gap,..rows.map(((label,value))=>(paint(label,n:14pt,l:19pt),line-field(value,n:w))).flatten()))
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:16pt - 12pt,spacing:16pt - 12pt,justify:true)
  leaf({
    v(46pt);ce([哈尔滨理工大学高等学历继续教育],n:20pt,w:"bold",l:27pt)
    v(89pt);ce([毕业论文（设计）],n:34pt,f:hei,w:"bold",l:42pt)
    v(123pt)
    let data=(([题　　目：],meta.title),([专　　业：],g("major")),([学　　号：],p("student_id")),
      ([学习形式：],p("learning")),([学生姓名：],names.join("、")),([指导教师：],p("advisor")))
    align(center,table(columns:(31mm,100.5mm),align:center+horizon,stroke:.55pt,inset:(x:4pt,y:5pt),
       ..data.map(((a,b))=>(paint(a,n:14pt,w:"bold",l:18pt),paint(b,n:14pt,w:"bold",l:18pt))).flatten()))
    v(17pt);ce([哈尔滨理工大学继续教育学院],n:13pt,w:"bold",l:17pt)
    if p("date")!=""{v(6pt);ce(p("date"),n:13pt,w:"bold",l:17pt)}

  })

  let body=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
  let has-head=body.any(x=>x.func()==heading and x.depth==1)
  let header={ce([哈尔滨理工大学高等学历继续教育毕业论文],n:9pt,l:12pt);v(3pt);line(length:100%,stroke:1.2pt);v(1.3pt);line(length:100%,stroke:.45pt)}
  let folio(n)=ce(n,n:9pt,l:14pt)
  let front-foot=context folio([-#counter(page).display("I")-])
  let front-sheet=(..sheet,header:header,footer:front-foot,header-ascent:9mm,footer-descent:10mm)
  let body-sheet=(..sheet,header:header,footer:context folio([- #counter(page).display("1") -]),header-ascent:9mm,footer-descent:10mm)
  let mark(..x)={
    let a=x.pos()
    if a.len()==1{[第#str(a.first())章]}else if a.len()==5{[#{a.last()}.]}else{a.map(str).join(".")}
  }
  set heading(numbering:mark)
  show heading:it=>{
    let v=calc.min(it.level,4)
    let sz=(18pt,15pt,14pt,12pt).at(v - 1)
    let font=(hei,hei,hei,hei).at(v - 1)
    let weight=if v<=4{"bold"}else{"regular"}
    let num=context if it.numbering!=none{[#counter(heading).display(it.numbering) #h(.38em)]}
    let label=paint([#if it.depth==5{h(2em)}#num#it.body],n:sz,f:font,w:weight,l:(36pt,22.5pt,21pt,16pt).at(v - 1))
    block(width:100%,above:(12pt,6pt,4pt,5pt).at(v - 1),below:(6pt,6pt,4pt,4pt).at(v - 1),sticky:true,
      if v==1 and true{align(center,label)}else{label})
  }
  let abstract(en)={
    let sl=if en{"abstract-en"}else{"abstract"}
    if q(sl)!=[]{
      np()
      ce(if en{if g("language_title_en")==""{meta.title}else{g("language_title_en")}}else{meta.title},n:18pt,f:if en{latin-serif}else{hei},w:"bold",l:31pt);v(13pt)
      heading(level:1,numbering:none,if en{[Abstract]}else{[摘　要]})
      {set text(font:if en{latin-serif}else{face});q(sl)}
      let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
      if kw.len()>0{v(14pt);{set par(first-line-indent:0pt);[#text(if en{[Key words ]}else{[关键词　]},weight:"bold")#kw.join(if en{"; "}else{"；"})]}}

    }
  }
  let make-toc()=if has-head{
    np()
    ce([目  录],n:18pt,w:"bold",f:hei,l:24pt)
    v(18pt)
    block({
      set text(font:face,size:12pt)
      set par(first-line-indent:0pt,leading:16pt - 12pt,spacing:16pt - 12pt)
      outline(title:none,depth:3,indent:2em)
    })
  }
  np()
  set page(..front-sheet)
  counter(page).update(1)
  abstract(false);abstract(true);make-toc()
  np()
  set page(..body-sheet)
  counter(page).update(1)

  set figure.caption(separator:h(1em))
  show figure.caption:set text(size:10.5pt,font:face)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show math.equation.where(block:true):set math.equation(numbering:"（1）",number-align:right,supplement:[式])
  show cite: it=>super(it)
  show footnote.entry:set text(size:9pt,font:face)
  show figure.where(kind:table): f=>context{
    let idx=query(figure.where(kind:table)).position(g=>g.location()==f.location())
    let mark=label("oni-table-first-"+str(if idx==none{0}else{idx}))
    show figure.caption: cap=>[#metadata(none)#mark#cap]
    show table:t=>{
      set text(size:10.5pt)
      let hd=t.children.at(0,default:none)
      if hd!=none and hd.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let continued=table.cell(colspan:hd.children.len(),inset:0pt,context {
          let loc=query(mark).at(0,default:none)
          let first=if loc==none{f.location().page()}else{loc.location().page()}
          if here().page()>first and f.caption!=none{block(width:100%,inset:(bottom:5pt),align(left,[续表(#numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())))]))}
        })
        table(columns:t.columns,align:t.align,inset:(x:3pt,y:4pt),stroke:none,
          table.header(continued,table.hline(stroke:1.5pt),..hd.children,table.hline(stroke:.5pt)),
          ..t.children.slice(1),table.hline(stroke:1.5pt))
      }else{t}
    }
    f
  }
  let ch=0
  for c in body{
    if c.func()==heading and c.depth==1{
      np();ch+=1
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      if c.body in ([结论],[结  论],[结　论]){heading(c.body,numbering:none)}else{c}
    }else{
      let no=calc.max(ch,1)
      show figure.where(kind:image):set figure(numbering:n=>[#[#(no)-#n]])
      show figure.where(kind:table):set figure(numbering:n=>[#[#(no)-#n]])
      show math.equation.where(block:true):set math.equation(numbering:n=>[（#(no)—#n）])
      c
    }
  }
  let chapter(c)={np();heading(c,numbering:none)}
  let refs()=if q("bibliography") not in ([],none){
    chapter([参考文献])
    render-bib(slots.bibliography,size:12pt,leading:16pt - 12pt,entry-spacing:16pt - 12pt)
  }
  let acknowledgements()=if not blind and q("acknowledgements")!=[]{
    chapter([致  谢]);slots.acknowledgements
  }
  let appendix()=if q("appendix")!=[]{
    let xs=if q("appendix").func()==[].func(){q("appendix").children}else{(q("appendix"),)}
    let root(x)=x.func()==heading and x.depth==1
    let k=xs.position(root)
    if k!=none{
      let last=xs.slice(0,k).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
      let at=if last!=none and xs.at(last).func()==(context []).func(){last}else{k}
      xs=xs.slice(at,k)+(xs.at(k),)+xs.slice(0,at)+xs.slice(k+1)
    }
    let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    let ix=0
    if k==none{chapter([附录]);reset();ix=1}
    for x in xs{
      if root(x){
        np();reset();ix+=1
        let head=heading(numbering:none,[附录 #numbering("A",ix) #x.body])
        let lab=x.at("label",default:none);if lab==none{head}else{[#head#lab]}
      }else{
        let no=numbering("A",calc.max(ix,1))
        show figure.where(kind:image):set figure(numbering:n=>[#no#[-]#n])
        show figure.where(kind:table):set figure(numbering:n=>[#no#[-]#n])
        show math.equation.where(block:true):set math.equation(numbering:n=>[（#no—#n）])
        x
      }
    }
  }
  acknowledgements();refs();appendix()
}
