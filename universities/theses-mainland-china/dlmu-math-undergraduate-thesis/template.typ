#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=(..latin-serif,..zh-serif)
  let base=(paper:"a4",margin:(left:30mm,right:25mm,top:25mm,bottom:25mm))
  let fmt(c,n:12pt,f:face,w:"regular")=text(c,font:f,size:n,weight:w)
  let decor(c)=block({set par(first-line-indent:0pt,justify:false,leading:5pt);c})
  let centered(c,n:16pt,f:face,w:"bold")=align(center,decor(fmt(c,n:n,f:f,w:w)))
  let end()=pagebreak(weak:true)
  let leaf(c)=page(paper:"a4",margin:(left:30mm,right:25mm,top:25mm,bottom:25mm),
    header:none,footer:none,numbering:none,c)
  let fn(c)=if c.func()==[].func(){c.children}else{(c,)}
  let ch(c)=c.func()==heading and c.depth==1
  let body=fn(slots.body)
  let numbering-rule(..args)={
    let n=args.pos()
    if n.len()==1{[第#n.first()章]}else{numbering("1.1",..n)}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:7pt,first-line-indent:(amount:2em,all:true),spacing:0pt,justify:true)
  set heading(numbering:numbering-rule)
  show heading:x=>{
    let d=x.level
    let n=(16pt,14pt,12pt,12pt).at(d - 1,default:12pt)
    if d==1 and x.numbering==none{block(width:100%,sticky:true,above:8pt,below:10pt,centered(x.body,n:n))}
    else{
      block(sticky:true,above:if d==1{8pt}else{6pt},below:if d==1{10pt}else{6pt},decor(context fmt(
        [#counter(heading).display(x.numbering)#h(1em)#x.body],n:n,w:"bold")))
    }
  }
  let sec(t)=heading(t,numbering:none)
  if p("signed_cover_pdf")!=""{oni-embed-pdf-pages(p("signed_cover_pdf"),pages:(1,2))}
  else if not blind{
    leaf({
      place(left+top,dx:-10mm,dy:64mm,align(center,stack(dir:ttb,spacing:3mm,
        line(angle:90deg,length:27mm,stroke:(paint:luma(140),thickness:.45pt,dash:"dotted")),
        fmt([装],n:8pt),line(angle:90deg,length:27mm,stroke:(paint:luma(140),thickness:.45pt,dash:"dotted")),
        fmt([订],n:8pt),line(angle:90deg,length:27mm,stroke:(paint:luma(140),thickness:.45pt,dash:"dotted")),
        fmt([线],n:8pt),line(angle:90deg,length:27mm,stroke:(paint:luma(140),thickness:.45pt,dash:"dotted")))))
      v(24mm);centered([大连海事大学],n:19pt);v(21mm)
      centered([毕 业 论 文],n:32pt);v(1fr)
      centered(p("date"),n:12pt,w:"regular");v(49mm)
    })
    leaf({
      v(51mm);centered(meta.title,n:16pt,w:"regular");v(32mm)
      let item(k,c)=(fmt(k,n:14pt),block(width:100%,inset:(bottom:1pt),stroke:(bottom:.5pt),centered(c,n:14pt,w:"regular")))
      align(center,block(width:118mm,grid(columns:(39mm,1fr),row-gutter:17mm,align:(left+horizon,center+horizon),
        ..item([专业班级：],p("student_class")),..item([姓　　名：],authors.join("　")),..item([指导教师：],p("advisor")))))
      v(1fr);centered([理学院],n:16pt,w:"regular");v(42mm)
    })
  }
  let folio(k)=context centered(counter(page).display(k),n:9pt,w:"regular")
  set page(..base,header:none,footer:folio("I"),footer-descent:7mm,numbering:none)
  set par(leading:7pt,first-line-indent:(amount:2em,all:true),spacing:7pt,justify:true)
  counter(page).update(1)
  if "abstract" in slots{
    centered([摘　　要]);v(10pt);slots.abstract
    if meta.keywords_list.len()>0{v(14pt);block({set par(first-line-indent:0pt);strong([关键词：]);strong(meta.keywords_list.join("，"))})}
    end()
  }
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    centered([ABSTRACT],f:latin-serif);v(10pt);slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{v(14pt);block({set par(first-line-indent:0pt);strong([Keywords: ]);meta.keywords_en_list.join(", ")})}
    end()
  }
  if body.any(ch){
    centered([目　　录]);v(10pt)
    show outline.entry:it=>{
      let where=it.element.location()
      link(where,it.indented(it.prefix(),[
        #it.body()#h(.2em)#box(width:1fr,it.fill)#h(.2em)
        #context numbering("1",..counter(page).at(where))
      ]))
    }
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    outline(title:none,depth:3,indent:1.5em)
  }
  if g("symbols")!=""{end();centered([物理量名称及符号表]);for l in g("symbols").split("\n"){par(l)}}
  end()
  let hd=block(width:100%,inset:(bottom:1pt),stroke:(bottom:.4pt),centered(meta.title,n:9pt,w:"regular"))
  set page(..base,header:hd,header-ascent:5mm,footer:folio("1"),footer-descent:7mm,numbering:none)
  counter(page).update(1)
  centered(meta.title);v(12pt)
  set figure(gap:6pt)
  set math.equation(supplement:[式])
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt,font:face)
  show figure.caption:set par(first-line-indent:0pt,leading:2.6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:2.6pt,justify:false)
  show figure.where(kind:table):fg=>context{
    let token=("dlmu-table-start",fg.location())
    show figure.caption.where(position:top):cap=>block(width:100%,sticky:true,{metadata(token);cap})
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let cont=table.cell(colspan:n,inset:0pt,context{
          let anchor=query(metadata).find(x=>x.value==token)
          if anchor!=none and here().page()>anchor.location().page() and fg.numbering!=none{
            centered([表 #numbering(fg.numbering,..counter(figure.where(kind:table)).at(fg.location()))（续）],n:10.5pt,w:"regular")
            v(4pt)
          }
        })
        table(columns:(1fr,)*n,table.header(cont,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.6pt)),..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    };fg
  }
  let render(xs,prefix)={
    for kind in (image,table){counter(figure.where(kind:kind)).update(0)}
    counter(math.equation.where(block:true)).update(0)
    let num(i)=prefix+"."+str(i)
    show figure.where(kind:image):set figure(numbering:num)
    show figure.where(kind:table):set figure(numbering:num)
    set math.equation(numbering:i=>"("+num(i)+")",number-align:right)
    for x in xs{
      if ch(x) and x.body==[结论]{
        let z=sec(x.body)
        let l=x.at("label",default:none)
        if l==none{z}else{[#z#l]}
      }else{x}
    }
  }
  let ix=body.enumerate().filter(((_,x))=>ch(x)).map(((i,_))=>i)
  if ix.len()==0{render(body,"1")}
  else{
    for x in body.slice(0,ix.first()){x}
    for (i,k) in ix.enumerate(){
      if i>0{end()}
      render(body.slice(k,ix.at(i + 1,default:body.len())),str(i + 1))
    }
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    end();sec([参　考　文　献]);render-bib(slots.bibliography,size:10.5pt,leading:3pt,entry-spacing:0pt)
  }
  if not blind and "acknowledgements" in slots{end();sec([致　　谢]);slots.acknowledgements}
  if "appendix" in slots{
    let xs=fn(slots.appendix)
    let ix=xs.enumerate().filter(((_,x))=>ch(x)).map(((i,_))=>i)
    if ix.len()==0{end();sec([附　　录]);render(xs,"A")}
    else{
      for (i,k) in ix.enumerate(){
        end();let n=numbering("A",i + 1)
        let prefix=if i==0 and k>0{xs.slice(0,k)}else{()}
        let anchor=prefix.last(default:none)
        let anchored=anchor!=none and anchor.func()==(context {}).func()
        if anchored{anchor}
        keep-label(xs.at(k),sec([附录#n#h(1em)#text(size:0pt)[ ]#xs.at(k).body]))
        for q in (if anchored{prefix.slice(0,-1)}else{prefix}){q}
        render(xs.slice(k + 1,ix.at(i + 1,default:xs.len())),n)
      }
    }
  }
}
