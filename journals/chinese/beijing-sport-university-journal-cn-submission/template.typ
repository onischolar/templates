#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let has(k)=slots.at(k,default:[])!=[]
  let get(k)=meta.at(k,default:"")
  let split(v)=if v=="" or v==none{()}else{v.split(regex("\\s*[；;]\\s*")).filter(x=>x!="")}
  let au(a,k)=a.at("affiliation_list",default:()).filter(u=>u.at("name",default:"")!="").map(u=>u.at(if k=="affiliation"{"name"}else{"name_en"},default:""))
  let serif=(..latin-serif,..zh-serif)
  let sans=(..latin-sans,..zh-sans)
  let kai=(..latin-serif,..zh-kai)
  let plain(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(plain).join()}else if x.has("body"){plain(x.body)}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
  set text(font:serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:6pt,spacing:6pt,justify:true)
  show regex("[!-~]{56,}"):it=>it.text.clusters().chunks(11).map(s=>s.join()).join(sym.zws)
  let printed(body,font:serif,size:12pt,weight:"regular",place:left,above:0pt,below:0pt,keep:false)=block(width:100%,sticky:keep,above:above,below:below,align(place,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    body
  }))

  let first-note=if not named{[]}else{
    let f=get("funding")
    let c=get("corresponding_note")
    let arr=authors.filter(a=>a.at("corresponding",default:false))
    if f!=""{[基金项目：#f]}
    if get("first_author_note")!=""{if f!=""{linebreak()};[第一作者简介：#get("first_author_note")]}
    if c!="" or arr.len()>0{
      if f!="" or get("first_author_note")!=""{linebreak()}
      let from-meta=arr.map(a=>{
        let aff=a.at("affiliation",default:"")
        let pos=a.at("position",default:a.at("academic_title",default:""))
        let degree=a.at("degree",default:"")
        let mail=a.at("email",default:"")
        [#a.name#if aff!=""{[，#aff]}#if pos!=""{[，#pos]}#if degree!=""{[，#degree]}#if mail!=""{[，#link("mailto:"+mail,mail)]}]
      }).join("；")
      [通讯作者：#if c!=""{c}else{from-meta}]
    }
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
    let raw=plain(it.body)
    let intros=raw in ("绪论","前言","引言")
    let counts=counter(heading).at(it.location())
    let app-number=it.numbering!=none and number-text(numbering(it.numbering,..counts)).contains(regex("^(附录|[A-Z]\\.)"))
    let adjusted=if not app-number and counts.len()>0 and counts.first()>1{
      let front=query(heading.where(level:1)).first(default:none)
      if front!=none and (plain(front.body) in ("绪论","前言","引言")){(counts.first() - 1,)+counts.slice(1)}else{counts}
    }else{counts}
    let pre=if intros or it.numbering==none or raw.match(regex("^[0-9]+(?:[.．][0-9]+)*[.．]?[ \\u3000]+"))!=none{[]}else{[#numbering(it.numbering,..adjusted)#h(.65em)]}
    printed(pre+it.body,font:serif,size:12pt,weight:"bold",above:if it.level==1{18pt}else{6pt},below:6pt,keep:true)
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
      printed(displayed.map(a=>[#a.at(key)#if affiliation-numbers(a)!=""{super(affiliation-numbers(a))}]).join(if english{", "}else{"，"}),font:if english{latin-serif}else{kai},place:center,above:if english and get("title_en")=="" and get("subtitle_en")==""{6pt}else{0pt},below:4pt)
      for (i,u) in units.enumerate(){
        let v=if not english{u}else{displayed.map(a=>{
          let j=au(a,"affiliation").position(x=>x==u)
          if j==none{""}else{au(a,"affiliation_en").at(j,default:"")}
        }).find(x=>x!="")}
        if v!=none{ printed([#if units.len()>1{[#(i+1). #h(.25em)]}#v],font:if english{latin-serif}else{serif},size:10.5pt,place:center) }
      }
    }
  }

  printed([#meta.title#if first-note not in (none, []){footnote(first-note,numbering:fund-marker)}],font:sans,size:15pt,weight:"bold",place:center,below:6pt,keep:true)
  if get("subtitle")!=""{printed([——#get("subtitle")],place:center,below:4pt)}
  people()

  if has("abstract"){printed([*摘要：*#slots.abstract],size:12pt,above:6pt)}
  if meta.keywords_list.len()>0{printed([*关键词：*#meta.keywords_list.join("；")],size:12pt,below:6pt)}

  slots.body
  if has("notes"){printed([注释],font:sans,weight:"bold",above:6pt,keep:true);slots.notes}

  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    printed([参考文献],font:sans,size:12pt,weight:"bold",above:6pt,below:4pt,keep:true)
    render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)
  }

  if named{
    if has("biography"){printed([*作者简介：*#slots.biography],size:10.5pt,above:6pt)}
    if has("author-note"){printed(slots.at("author-note"),size:10.5pt,above:4pt)}
    if get("corresponding_address")!=""{printed([通信地址及邮编：#get("corresponding_address")],size:10.5pt)}
    if get("corresponding_phone")!=""{printed([联系电话：#get("corresponding_phone")],size:10.5pt)}
    if has("acknowledgements"){printed(slots.acknowledgements,size:10.5pt)}
  }

  if get("title_en")!=""{printed(get("title_en"),font:latin-serif,size:14pt,weight:"bold",place:center,above:6pt,keep:true)}
  if get("subtitle_en")!=""{printed([—#get("subtitle_en")],font:latin-serif,place:center)}
  people(english:true)
  if has("abstract-en"){printed([*Abstract:* #slots.at("abstract-en")],font:latin-serif,size:10.5pt,above:4pt)}
  if meta.keywords_en_list.len()>0{printed([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}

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
  if has("appendix"){render-appendix(slots.appendix, bare:{printed([附录],font:sans,weight:"bold",above:6pt,keep:true)})}
  if has("research-materials"){printed([研究材料],font:sans,weight:"bold",above:6pt,keep:true);slots.at("research-materials")}
}
