#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let english=m("program")=="应用英语"
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let kai=(..zh-kai,..latin-serif)
  let fang=(..zh-fangsong,..latin-serif)
  let gap=if english {12pt} else {10pt}
  let body-font=if english {fang} else {song}
  let bsize=if english {16pt} else {12pt}
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:31.7mm,top:28mm,bottom:25mm),header:none,footer:none,numbering:none)
  set text(font:body-font,lang:"zh",size:bsize,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
  let centred(body,font:hei,size:16pt)=align(center,{set par(first-line-indent:0pt,justify:false);text(body,font:font,size:size)})
  if named {
    if not english {
      {set par(first-line-indent:0pt);text([附件3：毕业设计成果（产品设计类）],font:fang,size:16pt)}
      v(12mm)
    }
    align(center,image(if english {"assets/logo-english.png"} else {"assets/logo-mechatronic.png"},width:if english {34.9mm} else {25.9mm}, alt: "湖南三一工业职业技术学院三一标志"))
    v(if english {19mm} else {10mm})
    align(center,image(if english {"assets/wordmark-english.png"} else {"assets/wordmark-mechatronic.png"},width:139.4mm, alt: "湖南三一工业职业技术学院校名"))
    v(5mm)
    centred([毕 业 设 计],font:kai,size:48pt)
    v(20mm)
    align(center,block(width:135mm,{
      set text(font:hei,size:16pt)
      set par(first-line-indent:0pt,justify:false)
      let line(x)=block(width:100%,stroke:(bottom:.45pt),inset:(bottom:1pt),x)
      grid(columns:(29mm,1fr),row-gutter:if english {6mm} else {5mm},
        [题　　目],line(meta.title),[专　　业],line(if english {[应用英语]} else {[机电一体化技术]}),
        [班　　级],line(m("class_info")),[学生姓名],line([#names.map(x=>box(x)).join([、])　 学号 #m("studentid")]),
        [指导教师],line(m("advisor")),[日　　期],line(m("date")))
    }))
    if m("declaration")!="" {pagebreak(weak:true);oni-embed-pdf-pages(m("declaration"))}
    pagebreak(weak:true)
  }
  set page(paper:"a4",margin:(x:if english {31.7mm} else {27.5mm},top:28mm,bottom:25mm),
    header:none,numbering:none,footer:align(center,context text(if english {counter(page).display("1")} else {[- #counter(page).display("1") -]},font:song,size:9pt)))
  counter(page).update(1)
  set heading(numbering:if english {"1.1."}else{"1.1"})
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:gap,below:gap)
  show heading.where(level:1): set text(font:if english {fang} else {hei},size:16pt,weight:if english {"regular"} else {"bold"})
  show heading.where(level:1): set align(if english {left} else {center})
  show heading.where(level:2): set text(font:if english {fang} else {song},size:if english {16pt} else {14pt},weight:if english {"regular"} else {"bold"})
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  {
    set text(font:if english {fang} else {song},size:12pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    outline(title:centred([目　录]),depth:3)
  }
  pagebreak(weak:true)
  if not named {centred(meta.title)}
  slots.body
  if slots.bibliography not in (none,[]) {
    centred([参考文献])
    set text(font:song,size:10.5pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    render-bib(slots.bibliography)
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
  if "appendix" in slots {pagebreak(weak:true);render-appendix(slots.appendix)}
}
