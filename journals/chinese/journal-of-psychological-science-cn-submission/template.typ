#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let has(k)=slots.at(k,default:[])!=[]
  let get(k)=meta.at(k,default:"")
  let au(a,key)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>if key=="affiliation_en"{u.at("name_en",default:"")}else{u.name})
  let serif=(..latin-serif,..zh-serif)
  let sans=(..latin-sans,..zh-sans)
  let kai=(..latin-serif,..zh-kai)
  let plain(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(plain).join()}else if x.has("body"){plain(x.body)}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
  set text(font:serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  show regex("[!-~]{56,}"):it=>it.text.clusters().chunks(11).map(s=>s.join()).join(sym.zws)
  let printed(body,font:serif,size:12pt,weight:"regular",place:left,above:0pt,below:0pt,keep:false)=block(width:100%,sticky:keep,above:above,below:below,align(place,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    body
  }))

  let first-note=if not named{[]}else{
    let fund=get("funding")
    let named-corresponding=authors.filter(a=>a.at("corresponding",default:false))
    let identity=named-corresponding.map(a=>{
      let mail=a.at("email",default:"")
      [#a.name#if mail!=""{[，#link("mailto:"+mail,mail)]}]
    }).join("；")
    if fund!=""{[基金项目：#fund]}
    if named-corresponding.len()>0{if fund!=""{linebreak()};[通讯作者：#identity]}
  }
  let fund-marker(n)=""
  let circle-number(n)=if n <= 20 {str.from-unicode(0x245f + n)}else if n <= 35 {str.from-unicode(0x3250 + n - 20)}else if n<=50{str.from-unicode(0x32b0 + n - 35)}else{box(circle(stroke:.45pt,inset:1pt,text(size:.75em,str(n))))}
  set footnote(numbering:n=>{
    let offset=if named and first-note not in (none, []) {1} else {0}
    circle-number(calc.max(1,n - offset))
  })
  show footnote.entry:set text(font:serif,size:9.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)

  set heading(numbering:"1.1")
  show heading:it=>context{
    let n=counter(heading).at(it.location())
    let level=it.level
    let pre=if it.numbering==none or plain(it.body).match(regex("^(?:[0-9]+(?:[.．][0-9]+)*[.．]?[ \\u3000]+|[（(][0-9]+[）)])"))!=none{[]}else if level>3{[#numbering("（1）",n.last())#h(.35em)]}else{[#numbering(it.numbering,..n)#h(.55em)]}
    let size=if level==1{13pt}else if level==2{12pt}else{10.5pt}
    printed(pre+it.body,font:if level>3{serif}else{sans},size:size,weight:if level>3{"regular"}else{"bold"},above:6pt,below:6pt,keep:true)
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set table(inset:(x:4pt,y:3pt),stroke:none)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>{
    let header=t.children.first(default:none)
    if header!=none and header.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      block(breakable:true,table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.85pt),..header.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.85pt)))
    }else{t}
  }
  let units=authors.map(a=>au(a,"affiliation")).flatten().dedup()
  let affiliation-numbers(a)=if units.len() < 2{""}else{au(a,"affiliation").dedup().map(u=>str(units.position(x=>x==u)+1)).join(",")}
  let people(english:false)={
    let key=if english{"name_en"}else{"name"}
    let displayed=authors.filter(a=>a.at(key,default:"")!="")
    if displayed.len()>0{
      printed(displayed.map(a=>[#a.at(key)#if affiliation-numbers(a)!=""{super(affiliation-numbers(a))}]).join(if english{", "}else{"，"}),font:if english{latin-serif}else{kai},place:center,below:4pt)
      for (i,u) in units.enumerate(){
        let v=if not english{u}else{displayed.map(a=>{
          let j=au(a,"affiliation").position(x=>x==u)
          if j==none{""}else{au(a,"affiliation_en").at(j,default:"")}
        }).find(x=>x!="")}
        if v!=none{ printed([#if units.len()>1{[#(i+1). #h(.25em)]}#v],font:if english{latin-serif}else{serif},size:10.5pt,place:center) }
      }
    }
  }

  let checked=get(if named{"self_check_report"}else{"blind_self_check_report"})
  let report=if named and checked==""{get("blind_self_check_report")}else{checked}
  if report!=""{printed(report,size:10.5pt,below:8pt)}
  if named and has("self-check"){printed(slots.at("self-check"),size:10.5pt,below:8pt)}
  if not named and has("blind-self-check"){printed(slots.at("blind-self-check"),size:10.5pt,below:8pt)}
  printed([#meta.title#if first-note not in (none, []){footnote(first-note,numbering:fund-marker)}],font:sans,size:16pt,weight:"bold",place:center,below:6pt,keep:true)
  if get("subtitle")!=""{printed([——#get("subtitle")],place:center,below:4pt)}
  people()

  if has("abstract"){printed([*摘要：*#slots.abstract],size:10.5pt,above:6pt)}
  if meta.keywords_list.len()>0{printed([*关键词：*#meta.keywords_list.join("；")],size:10.5pt,below:6pt)}

  if get("clc")!=""{printed([中图分类号：#get("clc")],size:10.5pt)}
  slots.body
  if named and has("acknowledgements"){printed(slots.acknowledgements,size:10.5pt,above:6pt)}

  if slots.bibliography not in (none,[]){
    printed([参考文献],font:sans,size:12pt,weight:"bold",above:6pt,below:4pt,keep:true)
    render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:5pt)
  }

  if get("title_en")=="" and get("subtitle_en")=="" and authors.any(a=>a.at("name_en",default:"")!=""){v(6pt)}
  if get("title_en")!=""{printed(get("title_en"),font:latin-serif,size:14pt,weight:"bold",place:center,above:6pt,keep:true)}
  if get("subtitle_en")!=""{printed([—#get("subtitle_en")],font:latin-serif,place:center)}
  people(english:true)
  if has("abstract-en"){printed([*Abstract:* #slots.at("abstract-en")],font:latin-serif,size:10.5pt,above:4pt)}
  if meta.keywords_en_list.len()>0{printed([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}

  if has("appendix"){printed([附录],font:sans,weight:"bold",above:6pt,keep:true);slots.appendix}
  if has("research-materials"){printed([研究材料],font:sans,weight:"bold",above:6pt,keep:true);slots.at("research-materials")}
}
