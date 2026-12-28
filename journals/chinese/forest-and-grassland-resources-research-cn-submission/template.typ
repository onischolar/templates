#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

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
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]))
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=all-units.dedup(key:u=>u.name)
  let en-unit(u)=all-units.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a)=a.affiliation_list.filter(u=>has(u.name)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let author-names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>[
    #if en{a.name_en}else{a.name}#if units.len()>1{super(ids(a).join(","))}
  ]).join(if en{[, ]}else{[，]})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or en-unit(u)!=none).map(((i,u))=>[
    #if units.len()>1{[#(i+1). ]}#if en{en-unit(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  let frame=(paper:"a4",margin:(x:22.3mm,top:38mm,bottom:42mm),numbering:"1",number-align:center+bottom)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:20pt)
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:10pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.2pt,spacing:6.2pt,justify:true)
  let row(c,fs:9pt,face:zh-serif,where:left,weight:"regular",pitch:15.1pt,gap:0pt,inset:7.2mm)=block(width:100%,above:gap,below:gap,inset:(x:inset),{
    set text(font:face,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(2pt,pitch - fs),spacing:calc.max(2pt,pitch - fs),justify:where==left)
    align(where,c)
  })
  let front={
    row(meta.title,fs:16.5pt,face:zh-strong,weight:"bold",where:center,pitch:25pt,gap:12pt,inset:0pt)
    if authors.len()>0{row(author-names(),fs:11.5pt,face:zh-kai,where:center,pitch:17.5pt,gap:4pt)}
    if units.len()>0{row([（#addresses()）],fs:7.5pt,where:center,pitch:12pt,gap:4pt)}
    if has(slot("abstract")){row([#strong[摘要：]#slot("abstract")],fs:8.6pt,gap:4pt)}
    if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],fs:8.6pt)}
    if has(get("classification")){row([#strong[中图分类号：]#get("classification")],fs:8.6pt)}
    if has(get("title_en")){row(get("title_en"),fs:13.3pt,face:latin-serif,where:center,weight:"bold",pitch:19pt,gap:10pt,inset:0pt)}
    if authors.any(a=>has(a.at("name_en",default:""))){row(author-names(en:true),fs:11.5pt,face:latin-serif,where:center,pitch:17pt,gap:4pt)}
    if units.any(u=>en-unit(u)!=none){row([(#addresses(en:true))],fs:7.5pt,face:latin-serif,where:center,pitch:12pt,gap:4pt)}
    if has(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],fs:10pt,face:latin-serif,pitch:15.3pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],fs:10pt,face:latin-serif,pitch:15.3pt)}
  }
  let note-list=()
  if authors.len()>0{
    if has(get("funding")){note-list.push([基金项目：#get("funding")])}
    if has(get("author_bio")){note-list.push([第一作者：#get("author_bio")])}
    if has(get("corresponding")){note-list.push([通信作者：#get("corresponding")])}
    for a in authors{
      if has(a.at("email",default:"")){note-list.push([#a.name　Email：#a.email])}
    }
  }
  let notes={
    if note-list.len()>0{
      line(length:30%,stroke:.5pt)
      for n in note-list{row(n,fs:8.6pt,pitch:12pt,inset:0pt)}
    }
  }
  // The designated sample lets an exceptionally long abstract continue on
  // a following page before the two-column body.
  context{
    let full=165.4mm
    if measure(front,width:full).height+measure(notes,width:full).height>555pt{
      set page(..frame,columns:1)
      if note-list.len()>0 and measure(notes,width:full).height < 200pt{
        place(bottom,float:true,clearance:8pt,notes)
        front
      }else{
        front
        notes
      }
    }else{
      place(top,scope:"parent",float:true,clearance:9pt,front)
      if note-list.len()>0{place(bottom,scope:"parent",float:true,clearance:8pt,notes)}
    }
  }
  set footnote.entry(separator:line(length:35%,stroke:.5pt),clearance:7pt,gap:3pt)
  show footnote.entry:set text(size:8.6pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6.2pt,justify:false)
  show heading:set block(above:6.2pt,below:6.2pt,sticky:true)
  show heading:h=>align(left,h)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:8.6pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:6.2pt,below:6.2pt)
  set table(align:left+top)
  show table.cell:set text(size:8.6pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  slot("body")
  if has(slot("appendix")){render-appendix(slot("appendix"))}
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")],fs:10pt,inset:0pt)}
  if has(slot("bib_manual")) or has(slot("bibliography")){
    heading(numbering:none)[参考文献：]
    if has(slot("bib_manual")) and slots.at("bib_entries",default:()).len()==0{slot("bib_manual")}
    else{render-bib(slot("bibliography"),size:7.5pt,leading:4.3pt,hanging-indent:2em)}
  }
}
