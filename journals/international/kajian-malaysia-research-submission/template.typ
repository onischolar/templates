#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let ms=meta.lang.starts-with("ms")
  let local(e,m)=if ms{m}else{e}
  let titlecase(t)=t.split(" ").enumerate().map(pair=>{
    let (i,w)=pair
    let chars=w.clusters()
    if chars.len()==0 or (i>0 and w in ("and","of","the","to","in","a","an","or","dan","di","ke","dari","yang")){w}
    else{upper(chars.first())+chars.slice(1).join()}
  }).join(" ")
  let combine(a,b)=if has(a) and has(b){a;parbreak();b}else if has(a){a}else{b}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("export_mode",d:"complete")
  let main=mode=="main"
  let complete=mode=="complete"
  let branch(k)=if named{s(k)}else{s(k+"-blind")}
  let aff(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let primary=if contacts.len()>0{contacts}else if authors.len()>0{(authors.first(),)}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"a4",margin:(left:44.7mm,right:38.1mm,top:38.1mm,bottom:66.04mm),numbering:"1",number-align:bottom+center,header:context{
    if mode!="title-page" and has(g("short_title")) and calc.even(counter(page).get().first()){
      block(width:100%,{set par(justify:false,first-line-indent:0pt);align(right,text(size:11pt,g("short_title")))})
    }
  })
  set text(font:("Times New Roman",)+latin-serif,size:11pt,top-edge:1em,bottom-edge:0pt,lang:if ms{"ms"}else{"en"},region:if ms{"MY"}else{"GB"})
  set par(justify:true,first-line-indent:0pt,leading:14.3pt,spacing:14.3pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:25.3pt,below:14.3pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,sticky:true,align(left,if h.body.has("text"){upper(h.body.text)}else{h.body}))
  show heading:set par(justify:false)
  show heading.where(level:2):h=>block(width:100%,sticky:true,align(left,if h.body.has("text"){titlecase(h.body.text)}else{h.body}))
  show heading.where(level:3):set text(weight:"bold",style:"normal")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:11pt,weight:"regular",style:"italic")
  show quote.where(block:true):q=>block(width:100%,inset:(left:.5in,right:.58in),above:25.3pt,below:25.3pt,{
    set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt,justify:true)
    text(size:11pt,q.body)
    if q.attribution!=none{parbreak();align(right,[— #q.attribution])}
  })
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure(supplement:local([Table],[Jadual]))
  show figure.where(kind:image):set figure(supplement:local([Figure],[Rajah]))
  set figure.caption(separator:[: ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:14.3pt,spacing:14.3pt)
  show figure.caption:set block(width:100%,sticky:true,below:6pt)
  show figure.caption:set align(left)
  set table(align:center,inset:4pt)
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:14.3pt,spacing:14.3pt)
  let nc=counter("submission-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    nc.step()
    context{
      let n=nc.get().first()
      [#metadata((number:n,body:f.body))<submission-note>#super(str(n))]
    }
  }
  let endnotes(manual:true)=context{
    let notes=query(<submission-note>).map(m=>m.value)
    if notes.len()>0 or (manual and has(s("notes"))){
      heading(numbering:none,local([Notes],[Nota Akhir]))
      for n in notes{block(width:100%,[#super(str(n.number)) #n.body])}
      if manual{s("notes")}
    }
  }
  set math.equation(numbering:"(1)",number-align:right)
  let section(t,c)=if has(c){heading(numbering:none,t);c;parbreak()}
  let title(t)=if has(t){block(width:100%,sticky:true,below:12pt,{set par(justify:false,first-line-indent:0pt,leading:14.3pt,spacing:14.3pt);align(left,text(size:11pt,weight:"bold",upper(t)))})}
  let titlepart(details:true)={
    title(meta.title)
    title(if ms{g("title_en")}else{g("title_ms")})
    if named and details{
      block(width:100%,below:12pt,{
        set par(first-line-indent:0pt,justify:false)
        align(center,authors.map(a=>[
          #a.name#if aff(a).len()>0{super(aff(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}
          #if a in primary{super[\*]}
        ]).join([, ]))
      })
      for (i,u) in units.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
      for a in primary{
        if has(a.at("email",default:"")){block(width:100%,[Correspondence: #a.name, #link("mailto:"+a.email,a.email)])}
      }
      
      if has(s("correspondence")){block(width:100%,s("correspondence"))}
      if has(s("author-note")){block(width:100%,s("author-note"))}
      if has(g("postal_address")){block(width:100%,[Postal address: #g("postal_address")])}

      if has(s("author-contributions")){section(local([Author contributions],[Sumbangan pengarang]),s("author-contributions"))}


    }

  }
  let appendices()=if has(s("appendix")){
    set par(spacing:25.3pt)
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:local([Appendix],[Lampiran]))
    set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
    show heading.where(level:1):h=>{
      for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
      block(width:100%,sticky:true,above:24pt,below:12pt,context strong([#local([Appendix],[Lampiran]) #counter(heading).display("A") #h.body]))
    }
    s("appendix")
  }
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=numbering(f.numbering,fnum(f))
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<journal-deferred>])
    if main {block(width:100%,above:6pt,below:6pt,text(style:"italic",if ms{if f.kind==image{[#f.supplement #n tersedia dalam fail rajah berasingan.]}else{[#f.supplement #n tersedia dalam fail jadual berasingan.]}}else{if f.kind==image{[#f.supplement #n is available in the Separate figures export.]}else{[#f.supplement #n is available in the Separate tables export.]}}))}
  }
  let record-table(t)=pdf.artifact([#metadata((kind:table,body:t,n:none))<journal-deferred>])

  let source(content)={
    show figure:f=>record(f)
    show table:t=>record-table(t)
    show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation):none
    show selector(list).or(enum).or(parbreak):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
    pdf.artifact(content)
  }
  let deferred(k,images:true)=context{
    let items=query(<journal-deferred>).map(m=>m.value).filter(m=>m.kind==k)
    for (i,x) in items.enumerate(){
      if images and (i>0 or main){pagebreak(weak:true)}
      if x.n==none{x.body;continue}
      let cap=[#strong[#x.supplement #x.n:] #if x.title!=none{x.title}]
      if k==table{
        block(width:100%,below:6pt,sticky:true,align(left,text(size:11pt,cap)))
        x.body
      }else{
        if images{align(center,x.body)}
        block(width:100%,above:6pt,align(left,text(size:11pt,cap)))
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,local([References],[Rujukan]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:14.3pt,entry-spacing:14.3pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let tail()={
    if named{
      section([BIODATA],s("author-bio"))
      if has(s("acknowledgements")) or has(s("funding")){heading(numbering:none,local([Acknowledgement],[Penghargaan]));s("acknowledgements");if has(s("funding")){parbreak();s("funding")}}
    }
    section(local([Author contributions],[Sumbangan pengarang]),if named{none}else{branch("author-contributions")})
    section(local([Competing interests],[Konflik kepentingan]),branch("competing-interests"))
    section(local([Ethics approval],[Kelulusan etika]),branch("ethics-statement"))
    section(local([Informed consent],[Persetujuan termaklum]),branch("consent"))
    section(local([Data availability],[Ketersediaan data]),branch("data-availability"))
    section(local([Declaration of generative AI use],[Pengisytiharan penggunaan AI generatif]),branch("ai-disclosure"))
  }
  let abst(c,keys,malay:false)={
    if has(c){block(width:100%,sticky:true,strong(if malay{[ABSTRAK]}else{[ABSTRACT]}));emph(c);parbreak()}
    if has(keys){block(width:100%,below:14pt,[#strong(if malay{[Kata kunci:]}else{[Keywords:]}) #keys])}
  }
  let abstractpart()={
    let en=if ms{s("abstract-en")}else{combine(s("abstract"),s("abstract-en"))}
    let my=if ms{combine(s("abstract"),s("abstract-ms"))}else{s("abstract-ms")}
    abst(en,if ms{meta.keywords_en_list.join(", ")}else{meta.keywords_list.join(", ")})
    abst(my,if ms{meta.keywords_list.join(", ")}else{g("keywords_ms")},malay:true)
  }
  if mode=="title-page"{set page(margin:1in);titlepart();if named{section([ACKNOWLEDGEMENTS],combine(s("acknowledgements"),s("funding")));section([BIODATA],s("author-bio"))};endnotes(manual:false)}
  else if mode in ("figures-file","tables-file"){
    source({s("body");s("tables");s("figures");appendices()})
    if mode=="figures-file"{deferred(image);section(local([Figure captions],[Kapsyen rajah]),s("figure-legends"))}
    else{deferred(table)}
    endnotes(manual:false)
  }else{
    titlepart(details:named)
    abstractpart()
    if complete{{set par(spacing:25.3pt);s("body");s("tables");s("figures")};tail();appendices();endnotes();refs();section(local([Figure captions],[Kapsyen rajah]),s("figure-legends"))}
    else{
      {
        show figure:f=>record(f)
        show table:t=>record-table(t)
        set par(spacing:25.3pt)
        s("body");s("tables");s("figures");tail();appendices()
      }
      endnotes()
      refs()
      context{if query(<journal-deferred>).any(m=>m.value.kind==table and m.value.n==none){block(width:100%,local([Uncaptioned tables are also included in the Separate tables export.],[Jadual tanpa kapsyen turut disertakan dalam fail jadual berasingan.]))}}
      deferred(image,images:false)
      section(local([Figure captions],[Kapsyen rajah]),s("figure-legends"))
    }
  }
}
