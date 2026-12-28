#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let get(k)=meta.at(k,default:"")
  let has(k)=slots.at(k,default:[])!=[]
  let split(v)=if v=="" or v==none{()}else{v.split(regex("\\s*[；;]\\s*")).filter(x=>x!="")}
  let au(a,k)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>u.at(if k=="affiliation_en"{"name_en"}else{"name"},default:""))
  let serif=(..latin-serif,..zh-serif)
  let sans=(..latin-sans,..zh-sans)
  let kai=(..latin-serif,..zh-kai)
  let circle-number(n)=if n<=20{str.from-unicode(0x245f+n)}else if n<=35{str.from-unicode(0x324f+n - 19)}else if n<=50{str.from-unicode(0x32b0+n - 35)}else{box(circle(stroke:.45pt,inset:1pt,text(size:.75em,str(n))))}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:5.1pt,spacing:5.1pt,justify:true,first-line-indent:(amount:21pt,all:true))
  show regex("[!-~]{50,}"):it=>it.text.clusters().chunks(11).map(x=>x.join()).join(sym.zws)
  let row(body,font:serif,size:10.5pt,weight:"regular",alignment:left,above:0pt,below:0pt)=align(alignment,block(above:above,below:below,{
    set text(font:font,size:size,weight:weight)
    set par(leading:4pt,spacing:4pt,justify:false,first-line-indent:0pt)
    body
  }))
  let plain(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(plain).join()}else if x.has("body"){plain(x.body)}else{""}
  let figure-setup(body)={
    show figure.where(kind:image):set figure(supplement:[图])
    show figure.where(kind:table):set figure(supplement:[表])
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:table):set block(breakable:true)
    set figure.caption(separator:h(1em))
    show figure.caption:set align(center)
    show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt)
    show table:set par(first-line-indent:0pt,justify:false,leading:4pt)
    body
  }
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),numbering:none,header:none,footer:none)
  let corresponding-mark(n)="①"
  
  show footnote.entry:set text(font:kai,size:9pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  let funding=if named{get("funding")}else{""}
  row([#meta.title#if funding!=""{footnote([#funding],numbering:"*")}],size:16pt,weight:"bold")
  if get("subtitle")!=""{row([——#get("subtitle")],size:15pt)}
  let units=authors.map(a=>au(a,"affiliation")).flatten().dedup()
  let en-unit(a,i)=au(a,"affiliation_en").at(i,default:"")
  let print-authors(english:false)={
    let key=if english{"name_en"}else{"name"}
    let displayed=authors.filter(a=>a.at(key,default:"")!="")
    let corresponding=displayed.filter(a=>a.at("corresponding",default:false)).map(a=>a.name)
    let countries=get(if english{"author_countries_en"}else{"author_countries"}).split(regex("\\s*[；;]\\s*"))
    if displayed.len()>0{
      row(displayed.map(a=>{
        let country=countries.at(authors.position(x=>x==a),default:"")
        let nums=au(a,"affiliation").dedup().map(u=>str(units.position(x=>x==u)+1)).join(",")
        [#if country!=""{[\[#country\]]}#a.at(key)#if nums!=""{super(nums)}#if not english and a.name in corresponding{if a.name==corresponding.first(){footnote([#corresponding.join("、")为本文通讯作者。],numbering:corresponding-mark)}else{super("①")}}]
      }).join(if english{", "}else{"，"}),font:if english{serif}else{kai},size:if english{10.5pt}else{12pt},alignment:right,above:7.8pt)
      let labels=if english{
        units.map(u=>displayed.map(a=>{
          let i=au(a,"affiliation").position(x=>x==u)
          if i==none{""}else{en-unit(a,i)}
        }).find(v=>v!=""))
      }else{units}
      for (i,u) in labels.enumerate(){
        if u!=none and u!=""{ row([#(i+1).#u],font:if english{sans}else{serif},size:9pt,alignment:right) }
      }
    }
  }
  print-authors()
  if has("abstract"){row([#text(font:serif,weight:"bold")[摘要]：#slots.abstract],font:kai,size:9pt,above:4pt)}
  if meta.keywords_list.len()>0{row([#text(font:serif,weight:"bold")[关键词]：#meta.keywords_list.join("；")],font:kai,size:9pt)}
  if get("clc")!="" or get("document_code")!=""{
    row([#if get("clc")!=""{[中图分类号：#get("clc")]}#if get("document_code")!=""{[　　文献标识码：#get("document_code")]}],size:9pt)
  }
  set heading(numbering:(..v)=>{
    let n=v.pos();let i=n.last()
    if n.len()==1{numbering("一、",i)}else if n.len()==2{numbering("(一)",i)}else if n.len()==3{numbering("1.",i)}else{numbering("(1)",i)}
  })
  show heading:it=>context{
    let level=it.level
    let pre=if it.numbering==none or plain(it.body).match(regex(if level==1{"^[一二三四五六七八九十百]+[、．.]"}else if level==2{"^[（(][一二三四五六七八九十百]+[）)]"}else if level==3{"^[0-9]+[.．]"}else{"^[（(][0-9]+[）)]"}))!=none{[]}else{numbering(it.numbering,..counter(heading).at(it.location()))}
    block(sticky:true,above:4pt,below:4pt, width:100%,row([#h(21pt)#pre#it.body],font:if level==1{sans}else{serif},size:if level==1{12pt}else{10.5pt}))
  }
  show figure.caption:set text(font:sans,size:9pt)
  show table:set text(font:serif,size:9pt)
  set table(inset:3pt,stroke:.6pt)
  set math.equation(numbering:"(1)")
  figure-setup(slots.body)
  if has("appendix"){{
      let ap-content=slots.appendix
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        figure-setup(run.join())
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  if slots.bibliography not in (none,[],[ ]){row([参考文献],size:9pt,weight:"bold",above:4pt);render-bib(slots.bibliography,size:9pt,leading:4pt,entry-spacing:4pt)}
  if named and (has("biography") or has("author-note")) {
    row([作者简介：],size:9pt,above:4pt)
    if has("biography"){row(slots.biography,font:kai,size:9pt)}
    if has("author-note"){row(slots.at("author-note"),font:kai,size:9pt)}
  }
  if named and has("acknowledgements"){row(slots.acknowledgements,size:9pt)}
  if get("title_en")!=""{row(get("title_en"),font:latin-serif,size:14pt,above:7.8pt)}
  if get("subtitle_en")!=""{row([—#get("subtitle_en")],font:latin-serif)}
  print-authors(english:true)
  if has("abstract-en"){row([Abstract: #slots.at("abstract-en")],font:latin-serif,size:9pt,above:4pt)}
  if meta.keywords_en_list.len()>0 {row([Keywords: #meta.keywords_en_list.join("; ")],font:latin-serif,size:7.5pt)}
}
