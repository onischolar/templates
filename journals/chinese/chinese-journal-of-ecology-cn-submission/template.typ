#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let p(x)=x not in (none,"",[],[ ])
  let raw-units=au.map(a=>a.affiliation_list).flatten()
  let units=raw-units.map(u=>u.name).filter(p).dedup()
  let trans(u)={
    let a=raw-units.find(x=>x.name==u and p(x.at("name_en",default:none)))
    if a!=none{a.name_en}
  }
  let corr=au.filter(a=>a.at("corresponding",default:false))
  let contact=if p(get("corresponding")){get("corresponding")}else{
    corr.map(a=>[#a.name#if p(a.at("email",default:none)){[ E-mail: #a.email]}]).join("；")
  }
  let notes=(
    if named and p(get("funding")){get("funding")},
    if p(get("received_date")) or p(get("accepted_date")){[#if p(get("received_date")){[收稿日期：#get("received_date")]}#if p(get("accepted_date")){[#if p(get("received_date")){[　　]}接受日期：#get("accepted_date")]}]},
    if named and p(contact){[\*通信作者 #contact]},
  ).filter(x=>x!=none)
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,top:72pt,bottom:72pt),header:none,footer:none,numbering:none)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8.8pt,spacing:8.8pt)
  set par.line(numbering:n=>text(size:8pt,str(n)),number-clearance:11pt)
  show raw:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  let row(c,fs:10.5pt,pitch:19.3pt,font:zh-serif,weight:"regular",above:0pt,below:0pt)=block(width:100%,above:above,below:calc.max(below,pitch - fs),{
    set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:false)
    align(left,c)
  })
  set footnote.entry(separator:line(length:37%,stroke:.5pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let fmt(a,en:false,mark:false)={
    let nm=if en{a.name_en}else{a.name}
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#nm#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}#if mark{footnote(numbering:_=>[],notes.join(linebreak()))}]
  }
  let mark-cn=notes.len()>0 and au.len()>0
  row([#meta.title#if notes.len()>0 and not mark-cn{footnote(numbering:_=>[],notes.join(linebreak()))}],fs:22pt,pitch:40.4pt,weight:"bold",below:7pt)
  if au.len()>0{
    let c=au.position(a=>a.at("corresponding",default:false))
    let i=if c==none{0}else{c}
    row(au.enumerate().map(((j,a))=>fmt(a,mark:mark-cn and j==i)).join("　"),fs:14pt,pitch:25.8pt)
    if units.len()>0{row([( #units.enumerate().map(((j,u))=>[#if units.len()>1{[#(j+1) ]}#u]).join("；") )],fs:9pt,pitch:16.5pt)}
  }
  if notes.len()>0{counter(footnote).update(0)}
  if p(slot("abstract")){row([#strong[摘要]#h(1em)#slot("abstract")],pitch:15.2pt,above:7pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词]#h(1em)#meta.keywords_list.join("；")],pitch:15.2pt)}
  if p(get("title_en")){row(get("title_en"),fs:12pt,pitch:18pt,font:latin-serif,weight:"bold",above:7pt)}
  let en=au.filter(a=>p(a.at("name_en",default:none)))
  if en.len()>0{row(en.map(a=>fmt(a,en:true)).join(", "),font:latin-serif,pitch:15pt)}
  if units.any(u=>p(trans(u))){
    row([( #units.enumerate().filter(((i,u))=>p(trans(u))).map(((i,u))=>[#if units.len()>1{[#(i+1) ]}#trans(u)]).join("; ") )],fs:9pt,pitch:12.7pt,font:latin-serif)
  }
  if p(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],font:latin-serif+zh-serif,pitch:12.1pt,above:6pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif+zh-serif,pitch:12.1pt,below:10pt)}
  set heading(numbering:(..n)=>if n.pos().first()==0{[]}else{numbering("1.1.1.1",..n.pos())})
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8.8pt,below:8.8pt,sticky:true)
  // The 2025 bilingual CSL retains every reference field, but its Chinese citation abbreviation can be English.
  // Normalize citation-shaped Chinese author/year text only, retaining links and English author abbreviations.
  show regex("\\p{Han}\\s+et al\\.[，,]\\s*\\d{4}"):t=>text(t.text.replace(regex("\\s+et al\\."),"等"))
  set math.equation(numbering:"(1)",number-align:end)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.45em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(left,c))
  show figure.where(kind:image):set block(above:8pt,below:8pt)
  show figure.where(kind:image):f=>context{
    let no=if f.caption==none{none}else{numbering(f.numbering,..f.caption.counter.at(f.location()))}
    show block.where(above:.35em):b=>if b.body.func()==align{b}else{
      if no==none{b}else{align(left,text(font:latin-serif,size:9pt,weight:"bold",[Fig.#no #b.body]))}
    }
    f
  }
  show figure.where(kind:table):f=>context{
    let c=f.body.fields().at("children",default:(f.body,))
    let t=c.first()
    if f.caption==none or t.func()!=table{f}else{
      let tail=c.slice(1).join()
      let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
      let translated={show block:b=>if b.body.func()!=align{[Table #no #b.body]};tail}
      let note={show block:b=>if b.body.func()==align{b};tail}
      show block:set block(breakable:true)
      block(width:100%,sticky:true,above:8pt,below:5pt,{
        f.caption
        if p(translated){align(left,text(font:latin-serif,size:9pt,weight:"bold",translated))}
      })
      t;note;v(8pt)
    }
  }
  set table(stroke:none,align:left+top,inset:(x:2.5pt,y:2pt))
  show table:set text(font:zh-serif,size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  {
    show heading.where(level:1):it=>if it.body in ([引言],[前言],[绪论],[Introduction]){counter(heading).update(0)}else{it}
    slot("body")
  }
  if p(slot("appendix")){
    let app-label = [附录]
    let app = slot("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if named and p(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  if p(slots.bibliography) or slots.bib_entries.len()>0 {
    block(sticky:true,above:8.8pt,below:8.8pt,text(font:zh-serif,size:9pt,weight:"bold")[参考文献])
    let entries=slots.bib_entries
    let grouped=entries.filter(e=>e.lang=="zh")+entries.filter(e=>e.lang!="zh")
    if entries.len()>0{
      render-bib(slots.at("bib_manual", default: none),size:9pt,leading:4pt,entry-spacing:4pt,hanging-indent:2em)
      render-bib(oni-bib-default(mode:"hanging",entries:grouped),size:9pt,leading:4pt,entry-spacing:4pt,hanging-indent:2em)
    }else{render-bib(slots.bibliography,size:9pt,leading:4pt,entry-spacing:4pt,hanging-indent:2em)}
  }
  if named and p(get("author_bio")){row([#strong[作者简介]#h(1em)#get("author_bio")],pitch:19.3pt,above:8pt)}
}
