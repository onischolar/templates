#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

  let get(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=zh-serif
  let dims=(paper:"a4",margin:(left:24mm,right:23mm,top:23mm,bottom:20mm))
  let nofolio=(..dims,header:none,footer:none,numbering:none)
  let new()=pagebreak(weak:true)
  let title(c,n:16pt,f:zh-sans,w:"bold")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:5pt)
    text(c,font:f,size:n,weight:w)
  }))
  let centered-n(c,n:16pt)=title(c,n:n,f:face,w:"regular")
  let block-heading(c)=block(width:100%,sticky:true,above:9pt,below:9pt,title(c))
  let seq(xs)=if xs.func()==[].func(){xs.children}else{(xs,)}
  let ch(x)=x.func()==heading and x.depth==1
  let indexes(xs)=xs.enumerate().filter(((_,e))=>ch(e)).map(((i,_))=>i)
  let notation(..x)={let a=x.pos();if a.len()==1{[第#numbering("一",a.first())章]}else{numbering("1.1",..a)}}
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:6pt,spacing:0pt,first-line-indent:(amount:2em,all:true))
  set heading(numbering:notation)
  show heading:x=>{
    let head=if x.numbering==none{x.body}else{context [#counter(heading).display(x.numbering)#h(.8em)#x.body]}
    set par(first-line-indent:0pt,justify:false,leading:5pt)
    if x.level==1{block-heading(head)}else{
      block(sticky:true,above:8pt,below:7pt,text(head,size:if x.level==2{15pt}else{14pt},font:if x.level==2{zh-sans}else{face},weight:"regular"))
    }
  }
  let side(k,v)=grid(columns:(32mm,1fr),column-gutter:4mm,align:(left,bottom),
    text(k,font:zh-sans,size:14pt,weight:"bold"),
    block(width:100%,inset:(bottom:3pt),stroke:(bottom:.6pt),{set par(first-line-indent:0pt,justify:false,leading:5pt);text([#v],size:14pt)}))
  let sec(t,target:none)=labeled(heading(t,numbering:none),target:target)
  if not blind and get("cover_pdf")!=""{oni-embed-pdf-pages(get("cover_pdf"),pages:(1,))}
  else{
    page(..nofolio,{
      set par(first-line-indent:0pt)
      v(13mm)
      align(center,grid(columns:(25mm,89mm),column-gutter:5mm,align:center+horizon,image("njfu-emblem.jpeg",width:23mm),image("njfu-wordmark.jpeg",width:89mm)))
      v(8mm);title([本科毕业论文（设计）],n:31pt,w:"regular");v(21mm)
      align(center,block(width:139mm,{
        for (k,v) in (("题　　目：",meta.title),("学　　院：",get("college")),("专　　业：",get("major")),("班　　级：",get("class_name")),("学　　号：",get("student_id")),("学生姓名：",authors.join("、")),("指导教师：",if get("advisor_rank")==""{get("advisor")}else{[#get("advisor")　职称：#get("advisor_rank")]})){
          block(above:9pt,side(k,if blind and k!="题　　目："{[]}else{v}))
        }
      }))
      v(1fr);centered-n([#if get("date")!="" and not blind{get("date")}else{[二○二　年　月　日]}]);v(7mm)
    })
  }
  if not blind and "acknowledgements" in slots{
    page(..nofolio,{
      title([致　谢]);v(10pt)
      set text(font:zh-kai,size:12pt)
      slots.acknowledgements
      if authors.len()>0{v(10pt);align(right,par([作者：#authors.join("、")]))}
      if get("ack_date")!=""{v(5pt);align(right,par(get("ack_date")))}
    })
  }
  let folio(f)=context align(center,move(dy:6pt,text(numbering(f,..counter(page).get()),font:latin-serif,size:10.5pt)))
  let rawhead(t)=title(t)
  if "abstract" in slots or "abstract-en" in slots{
    set page(..dims,header:none,footer:folio("i"),footer-descent:0mm,numbering:none)
    counter(page).update(1)
    if "abstract" in slots{
      rawhead([摘　要]);v(10pt);slots.abstract
      if meta.keywords_list.len()>0{v(12pt);block([#strong([关键词：])#meta.keywords_list.join("；")])}
      new()
    }
    if "abstract-en" in slots{
      set text(font:latin-serif,lang:"en")
      if get("title_en")!=""{title(get("title_en"),f:latin-serif,w:"regular");v(5pt)}
      title([Abstract],f:latin-serif,w:"regular");v(9pt);slots.at("abstract-en")
      if meta.keywords_en_list.len()>0{v(12pt);block([#strong([Keywords:]) #meta.keywords_en_list.join("; ")])}
      new()
    }
  }
  let bs=seq(slots.body)
  if bs.any(ch){
    set page(..dims,header:none,footer:folio("I"),footer-descent:0mm,numbering:none)
    counter(page).update(1)
    rawhead([目　录]);v(10pt)
    show outline.entry:it=>{
      let pos=it.element.location()
      link(pos,it.indented(it.prefix(),[
        #it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)
        #context numbering("1",..counter(page).at(pos))
      ]))
    }
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    outline(title:none,depth:3,indent:2em)
    new()
  }
  set page(..dims,header:none,footer:folio("1"),footer-descent:0mm,numbering:none)
  set par(justify:true,leading:6pt,spacing:6pt,first-line-indent:(amount:2em,all:true))
  counter(page).update(1)
  set figure(gap:5pt)
  set figure.caption(separator:h(.45em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set math.equation(supplement:[式],number-align:right)
  set table(stroke:none,align:center+horizon,inset:(x:2.5pt,y:3pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  let by(k)=figure.where(kind:k)
  show figure.where(kind:image):fig=>align(center,block(width:88%,fig))
  show figure.where(kind:table):fg=>context{
    let nu=if fg.numbering!=none{numbering(fg.numbering,..counter(by(table)).at(fg.location()))}
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let cont=table.cell(colspan:n,inset:0pt,context if here().page()>fg.location().page() and fg.numbering!=none{
          block(inset:(bottom:5pt),centered-n([表 #nu（续）],n:10.5pt))
        })
        table(columns:(1fr,)*n,table.header(cont,table.hline(stroke:1.1pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.1pt))
      }else{it}
    }
    fg
  }
  let group(xs,prefix)={
    for k in (image,table){counter(by(k)).update(0)}
    counter(math.equation.where(block:true)).update(0)
    let n(i)=prefix+"-"+str(i)
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:i=>"("+n(i)+")")
    for x in xs{x}
  }
  let indices=indexes(bs)
  if indices.len()==0{group(bs,"1")}
  else{
    for x in bs.slice(0,indices.first()){x}
    for (v,k) in indices.enumerate(){if v>0{new()};group(bs.slice(k,indices.at(v + 1,default:bs.len())),str(v + 1))}
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    new();sec([参考文献]);render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:0pt)
  }
  if "appendix" in slots{
    let s=seq(slots.appendix);let ii=indexes(s)
    if ii.len()==0{new();sec([附录 A]);group(s,"A")}
    else{for (v,k) in ii.enumerate(){
      new();let n=numbering("A",v + 1)
      let intro=if v==0{s.slice(0,k)}else{()}
      if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
      sec([附录 #n#h(1em)#text(size:0pt)[ ]#s.at(k).body],target:s.at(k).at("label",default:none))
      counter(heading).update((v + 1,0))
      set heading(numbering:(..z)=>numbering("A.1",..z.pos()))
      group(intro+s.slice(k + 1,ii.at(v + 1,default:s.len())),n)
    }}
  }
}
