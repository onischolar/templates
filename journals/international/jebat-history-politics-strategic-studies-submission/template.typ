#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let ms=meta.lang_code=="ms"
  let ar=meta.lang_code=="ar"
  let l(e,m,a:[]) = if ar{a}else if ms{m}else{e}
  let combine(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let mode=m("export_mode",d:"main")
  let complete=mode=="complete"
  let affs(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults.with(quote-inset:(x:12.7mm))
  show:oni-figures.with(layout:p=>{
    oni-figure-layout(p)
    v(7pt)
  })
  set page(paper:"a4",margin:25.4mm)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12.7mm,all:false),leading:15.6pt,spacing:15.6pt,justify:true)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:27.6pt,below:27.6pt)
  show heading:set text(size:12pt,weight:"bold")
  set page(header:context{
    set text(size:10pt)
    set par(first-line-indent:0pt,justify:false)
    if counter(page).get().first()==1{[Jebat: Malaysian Journal of History, Politics & Strategic Studies]}
    else if named{if has(m("running_authors")){m("running_authors")}else{authors.map(a=>a.name).join(", ")}}
  },footer:context{
    set text(size:10pt)
    set par(first-line-indent:0pt,justify:false)
    align(right,[Jebat | #counter(page).display("1")])
  })
  show heading.where(level:2):h=>block(width:100%,sticky:true,above:27.6pt,below:13.8pt,inset:(left:12.7mm),strong(h.body))
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  let nc=counter("jebat-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    nc.step()
    context{
      let i=nc.get().first()
      [#metadata((index:i,body:f.body))<jebat-endnote>#link(label("jebat-note-"+str(i)),super(str(i)))]
    }
  }
  let title(t)=if has(t){block(width:100%,sticky:true,below:13.8pt,align(center,text(font:("Cambria Math",)+latin-serif,size:14pt,t)))}
  let people(details:false)=if named and authors.len()>0{
    let institutes=authors.map(a=>affs(a)).flatten().dedup()
    block(width:100%,above:10pt,below:10pt,align(center,{
      set text(font:("Arial",)+latin-sans,size:9pt)
      set par(first-line-indent:0pt,justify:false,leading:11.7pt,spacing:5pt)
      for (i,a) in authors.enumerate(){
        if i>0{if i==authors.len()-1{[ & ]}else{[, ]}}
        upper(a.name)
        let n=affs(a).map(x=>str(institutes.position(y=>y==x)+1))
        if n.len()>0{super(n.join(","))}
        if a.at("corresponding",default:false){super("*")}
      }
      parbreak()
      for (i,f) in institutes.enumerate(){[#super(str(i+1))#f];parbreak()}
      for a in authors{
        if has(a.at("email",default:"")) and (details or a.at("corresponding",default:false)){
          text(font:latin-serif,size:9pt,[#l([Corresponding author],[Penulis koresponden]): #a.email]);parbreak()
        }
      }
    }))
  }
  let keys=meta.keywords_list.join("; ")
  let abs(c,k,lab,kw)=if has(c) or has(k){
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt)
    if has(c){block(width:100%,sticky:true,above:13.8pt,below:13.8pt,align(center,emph(lab)));c;parbreak()}
    if has(k){block(width:100%,above:13.8pt,[#strong(kw) #k])}
  }
  let front(details:false)={
    title(meta.title)
    title(m("title_other"))
    people(details:details)
    let english=if ms{s("abstract-en")}else{combine(s("abstract"),s("abstract-en"))}
    let malay=if ms{combine(s("abstract"),s("abstract-ms"))}else{s("abstract-ms")}
    if ms{abs(malay,keys,[Abstrak],[Kata kunci:]);abs(english,m("keywords_other"),[Abstract],[Keywords:])}
    else{abs(english,keys,[Abstract],[Keywords:]);abs(malay,m("keywords_other"),[Abstrak],[Kata kunci:])}
    if details and named{
      if has(s("contact-details")){s("contact-details");parbreak()}
      if has(m("word_count")){[#l([Word count],[Jumlah perkataan]): #m("word_count")];parbreak()}
    }
  }
  if mode=="title-page"{front(details:true);return}
  front(details:complete)
  if mode=="main" and named and (has(s("contact-details")) or has(m("word_count"))){
    block(width:100%,above:7pt,below:7pt,text(size:10pt,l([Additional contact information and word count are included in the separate title page.],[Maklumat hubungan tambahan dan jumlah perkataan disediakan dalam halaman judul berasingan.])))
  }
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:l([Figure],[Rajah],a:[شكل]))
  show figure.where(kind:table):set figure(supplement:l([Table],[Jadual],a:[جدول]))
  show figure.caption:c=>context block(width:100%,sticky:c.kind==table,above:6pt,below:6pt,align(center,[
    #c.supplement #if c.numbering!=none{[#c.counter.display(c.numbering): ]}#c.body
  ]))
  set table(align:start+top,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set math.equation(numbering:"(1)")
  set footnote(numbering:"1")
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  for k in ("body","figures","tables"){if has(s(k)){s(k);parbreak()}}
  if named{
    let a=(s("acknowledgements"),s("funding")).filter(has)
    if a.len()>0{heading(numbering:none,l([Acknowledgement],[Penghargaan],a:[الشكر والتقدير]));a.join(parbreak())}
  }
  context{
    let entries=query(<jebat-endnote>).map(e=>e.value)
    if entries.len()>0 or has(s("notes")){
      heading(numbering:none,l([Notes],[Nota]))
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
      for e in entries{block(width:100%,[#metadata(none)#label("jebat-note-"+str(e.index))#super(str(e.index)) #e.body])}
      if has(s("notes")){s("notes")}
    }
  }
  if has(s("bibliography")){
    heading(numbering:none,l([References],[Rujukan],a:[المراجع]))
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:12.7mm)
  }
  if has(s("appendix")){
    
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[#l([Appendix],[Lampiran],a:[الملحق]) #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:l([Appendix],[Lampiran],a:[الملحق]))
    show heading.where(level:1):h=>context{
      pagebreak(weak:true)
      block(width:100%,sticky:true,above:13.8pt,below:13.8pt,strong([#counter(heading).display(h.numbering). #h.body]))
    }
    let part(run)=if run.len()>0{context{
      let a=numbering("A",calc.max(1,counter(heading).get().first()))
      set figure(numbering:n=>a+str(n))
      set math.equation(numbering:n=>[(#a#n)])
      run.join()
    }}
    let parts=s("appendix").at("children",default:(s("appendix"),))
    let run=()
    if not parts.any(x=>x.func()==heading and x.depth==1){heading[ ]}
    for x in parts{
      if x.func()==heading and x.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        x
      }else{run.push(x)}
    }
    part(run)
  }
}
