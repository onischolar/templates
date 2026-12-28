#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let science=m("scheme")!="文经管类"
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let kai=(..zh-kai,..latin-serif)
  let frame=(paper:"a4",margin:(left:35mm,right:25mm,top:30mm,bottom:25mm))
  let lead=10.5pt
  let running=if science {[浙江经贸职业技术学院毕业论文（设计）]} else {[浙江经贸职业技术学院毕业论文]}
  let title(body,size:16pt,font:song)=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    text(body,size:size,font:font,weight:"bold")
  })
  set document(title:meta.title,author:names)
  set text(font:song,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  if not meta.is_blind {
    set page(..frame,numbering:none,header:none,footer:none)
    line(length:100%,stroke:.5pt)
    v(17mm)
    align(center,image("wordmark.png",width:129.8mm,alt:"浙江经贸职业技术学院"))
    v(9mm)
    title([毕 业 论 文（设计）],size:20pt,font:hei)
    v(14mm)
    align(center,image("school-seal.png",width:40mm,alt:"浙江经贸职业技术学院校徽"))
    v(23mm)
    block(width:100%,{
      set text(font:kai,size:16pt)
      set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:14pt)
      let row(l,val)=grid(columns:(26mm,1fr),column-gutter:2mm,
        text(l,font:hei,weight:"bold"),block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),val))
      row([题　目],meta.title)
      row([指导老师],m("advisor"))
      row([专业班级],m("class_info"))
      row([姓　名],names.map(x=>box(x)).join([、]))
      row([学　号],m("studentid"))
    })
    if m("date")!="" {v(8mm);title(m("date"),size:16pt)}
    pagebreak()
  }
  let header=align(center,block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),text(running,font:song,size:10.5pt)))
  let footer= context align(center,text([第#counter(page).display("1")页],font:song,size:9pt))
  set page(..frame,numbering:"1",header:header,footer:footer,header-ascent:10mm,footer-descent:7mm)
  counter(page).update(1)
  set heading(numbering:(..ns)=>{
    let a=ns.pos();let n=a.last()
    if science {numbering("1.1",..a)}
    else if a.len()==1 {[#numbering("一",n)、]} else if a.len()==2 {[（#numbering("一",n)）]}
    else if a.len()==3 {[#n、]} else if a.len()==4 {[（#n）]} else {numbering("1.1",..a)}
  })
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set text(font:if science {hei}else{song},size:12pt,weight:"bold")
  show heading.where(level:1): set text(size:14pt)
  show heading.where(level:1): set block(above:if science {31.5pt}else{lead},below:if science {23pt}else{lead})
  show heading.where(level:2): set block(above:if science {22.5pt}else{lead},below:if science {11.25pt}else{lead})
  show heading: it=>if not science and it.numbering!=none {pad(left:24pt,it)} else {it}
  let plain-head(s)=heading(numbering:none,outlined:true,s)
  if "abstract" in slots {
    if meta.is_blind {title(meta.title)}
    strong[摘　要：];slots.abstract
    if meta.keywords_list.len()>0 {par([#strong[关键词：]#meta.keywords_list.join("；")])}
    pagebreak(weak:true)
  }
  if "abstract" in slots or "toc" in slots {
    title([目　　录])
    if slots.at("toc",default:none) not in (none,"",[],[ ],()) { slots.toc } else { outline(title:none,depth:3,indent:1em) }
  }
  set page(..frame,numbering:"1",header:header,footer:footer,header-ascent:10mm,footer-descent:7mm)
  counter(page).update(1)
  if "introduction" in slots {let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if intro-titled {
      for item in intro-nodes{
        if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
      }
    }else{plain-head[引言]; intro-content}}
  let chapter=heading.where(level:1)
  let group(v)=query(selector(chapter).before(v)).filter(x=>x.numbering!=none).at(-1,default:none)
  let nth(sel,n)=context {
    let items=query(sel)
    let it=items.at(n - 1,default:none)
    if it==none {str(n)} else {
      let h=group(it.location())
      if h==none {str(n)} else {
        let level=counter(heading).at(h.location()).first()
        let k=items.slice(0,n).filter(x=>group(x.location())==h).len()
        [#level.#k]
      }
    }
  }
  show figure.where(kind:image): set figure(numbering:n=>nth(figure.where(kind:image),n))
  show figure.where(kind:table): set figure(numbering:n=>nth(figure.where(kind:table),n))
  show figure.caption: set align(center)
  show figure.caption: set text(font:song,size:10.5pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:n=>[(#nth(math.equation.where(block:true),n))],number-align:right+horizon)
  slots.body
  if "conclusion" in slots {let section-content=slots.conclusion
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      
      for it in section-nodes {
        if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:true);it}}else{it}
      }
    } else { plain-head[结论];slots.conclusion }}
  if slots.bibliography not in (none,[]) {
    if science {plain-head[参考文献]} else {plain-head[#title([参考文献])]}
    render-bib(slots.bibliography)
  }
  if not meta.is_blind and "acknowledgements" in slots {plain-head[致谢];slots.acknowledgements}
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
  if "appendix" in slots {pagebreak(weak:true);render-appendix(slots.appendix, bare:{plain-head[附录]})}
}
