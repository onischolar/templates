#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let has(k)=slots.at(k,default:[])!=[]
  let get(k)=meta.at(k,default:"")
  let split(v)=if v=="" or v==none{()}else{v.split(regex("\\s*[；;]\\s*")).filter(x=>x!="")}
  let serif=(..latin-serif,..zh-serif)
  let kai=(..latin-serif,..zh-kai)
  let sans=(..latin-sans,..zh-sans)
  let cn-name(a)=a.name
  let en-name(a)=a.at("name_en",default:"")
  let plain(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(plain).join()}else if x.has("body"){plain(x.body)}else{""}
  let circle-number(n)=if n <= 20{str.from-unicode(0x245f + n)}else if n <= 35{str.from-unicode(0x3250 + n - 20)}else if n<=50{str.from-unicode(0x32b0 + n - 35)}else{box(circle(stroke:.45pt,inset:1pt,text(size:.75em,str(n))))}
  set document(title:meta.title,author:authors.map(cn-name))
  set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
  set text(font:serif,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:6pt,spacing:6pt,justify:true)
  show regex("[!-~]{56,}"):it=>it.text.clusters().chunks(11).map(s=>s.join()).join(sym.zws)
  let line-text(body,font:serif,size:12pt,weight:"regular",place:left,above:0pt,below:0pt,keep:false)=block(width:100%,sticky:keep,above:above,below:below,align(place,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    body
  }))
  let heading-size(level)=if level==1{14pt}else if level==2{12pt}else{11pt}
  set heading(numbering:"1.1")
  show heading:it=>context{
    let title=it.body
    let pre=if it.numbering==none or plain(title).match(regex("^[0-9]+(?:[.．][0-9]+)*[.．]?[ \\u3000]+"))!=none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.65em)]}
    line-text(pre+title,font:sans,size:heading-size(it.level),weight:"bold",above:6pt,below:6pt,keep:true)
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  set footnote(numbering:circle-number)
  show footnote.entry:set text(font:serif,size:9.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let caption-line(body,english:false,note:false)=block(width:100%,sticky:not note,above:if note{2pt}else{3pt},below:3pt,align(if note{left}else{center},{
    set text(font:if english{latin-serif}else{serif},size:if note{9pt}else{10.5pt},weight:if note{"regular"}else{"bold"})
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    body
  }))
  show figure.where(kind:image):set figure(supplement:[图],gap:4pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.65em),position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(font:serif,weight:"bold",size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let extra(c,notes)={
    set figure.caption(position:top)
    show block.where(above:.35em):x=>if (x.body.func()==align)==notes{
      caption-line(x.body,english:not notes,note:notes)
    }
    c
  }
  show figure:f=>context{
    let c=f.body.at("children",default:())
    let generated=c.len()==2 and c.last().func()==(context []).func()
    if f.kind in (image,table) and f.caption!=none and generated{
      block(above:8pt,below:8pt,breakable:f.kind==table,{
        block(sticky:true,{f.caption;extra(c.last(),false)})
        c.first()
        extra(c.last(),true)
      })
    }else{f}
  }
  set table(stroke:none,inset:(x:4pt,y:3pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>{
    let header=t.children.first(default:none)
    if header!=none and header.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      block(breakable:true,table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.85pt),..header.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.85pt)))
    }else{t}
  }
  line-text(meta.title,font:sans,size:18pt,weight:"bold",place:center,below:6pt,keep:true)
  if get("subtitle")!=""{line-text([——#get("subtitle")],size:14pt,place:center,below:6pt)}
  if authors.len()>0{line-text(authors.map(cn-name).join("　"),font:kai,place:center,below:6pt)}
  if has("abstract"){line-text([*摘要：*#slots.abstract],size:10.5pt,below:4pt)}
  if meta.keywords_list.len()>0{line-text([*关键词：*#meta.keywords_list.join("；")],size:10.5pt,below:4pt)}
  if named and authors.len()>0{
    let bio=authors.map(a=>{
      let role=a.at("position",default:a.at("academic_title",default:a.at("professional_title",default:"")))
      let aff=a.affiliation_list.map(u=>u.name).filter(x=>x!="").dedup().join("；")
      let email=a.at("email",default:"")
      [#a.name#if a.at("corresponding",default:false){[（通讯作者）]}#if aff!=none and aff!=""{[，#aff]}#if role!=""{[，#role]}#if email!=""{[。电子邮箱：#link("mailto:"+email,email)]}]
    })
    line-text([*作者简介：*#bio.join("；")],size:10.5pt,below:4pt)
  }
  if named and has("biography"){line-text(slots.biography,size:10.5pt,below:4pt)}
  if named and has("author-note"){line-text(slots.at("author-note"),size:10.5pt,below:4pt)}
  if get("title_en")!=""{line-text(get("title_en"),font:latin-serif,size:14pt,weight:"bold",place:center,above:6pt,keep:true)}
  if get("subtitle_en")!=""{line-text([—#get("subtitle_en")],font:latin-serif,size:12pt,place:center)}
  let en=authors.map(en-name).filter(x=>x!="")
  if en.len()>0{line-text(en.join(", "),font:latin-serif,place:center,below:4pt)}
  if has("abstract-en"){line-text([*Abstract:* #slots.at("abstract-en")],font:latin-serif,size:10.5pt,below:4pt)}
  if meta.keywords_en_list.len()>0{line-text([*Keywords:* #meta.keywords_en_list.join(", ")],font:latin-serif,size:10.5pt,below:6pt)}
  slots.body
  if has("appendix"){render-appendix(slots.appendix)}
  if named and has("acknowledgements"){line-text(slots.acknowledgements,size:10.5pt,above:6pt)}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    line-text([参考文献],font:sans,size:12pt,weight:"bold",above:6pt,below:4pt,keep:true)
    let refs=slots.bib_entries.enumerate().map(((i,e))=>e+(label:text(str(i+1)),))
    render-bib(({render-bib(slots.at("bib_manual", default: none));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:refs)}}),size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
}
