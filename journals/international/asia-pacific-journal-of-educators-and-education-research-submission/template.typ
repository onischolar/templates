#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let ms=meta.lang.starts-with("ms")
  let mode=g("export_mode",d:"main")
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let primary=if contacts.len()>0{contacts.first()}else if authors.len()>0{authors.first()}else{none}
  let aff(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  let fin(k)=if named{s(k)}else{s(k+"-blind")}
  let local(e,m)=if ms{m}else{e}
  let section(t,c)=if has(c){heading(numbering:none,t);c;parbreak()}
  let note-counter=counter("ils-endnote")
  let combine(a,b)=if has(a) and has(b){a;parbreak();b}else if has(a){a}else{b}
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,top-edge:1em,bottom-edge:0pt,lang:if ms{"ms"}else{"en"},region:if ms{"MY"}else{"GB"})
  set par(justify:true,first-line-indent:.5in,leading:7.98pt,spacing:7.98pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:19pt,below:7.98pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(justify:false)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:3):set align(left)
  show heading.where(level:4):it=>[#strong[#it.body.] #h(.2em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]] #h(.2em)]
  show heading.where(level:6):set text(style:"italic",size:11pt)
  show quote.where(block:true):q=>block(width:100%,inset:(left:.5in,right:0pt),above:19pt,below:19pt,{
    set par(first-line-indent:0pt,leading:7.98pt,spacing:7.98pt,justify:true)
    q.body
    if q.attribution!=none{parbreak();align(right,[— #q.attribution])}
  })
  set figure(numbering:"1",gap:6pt)
  set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:local([Table],[Jadual]))
  show figure.where(kind:image):set figure(supplement:local([Figure],[Rajah]))
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:7.98pt,spacing:7.98pt)
  show figure.caption:c=>context block(width:100%,sticky:true,below:6pt,align(left,{
    strong([#c.supplement #if c.numbering!=none{c.counter.display(c.numbering)}])
    linebreak()
    emph(c.body)
  }))
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:7.98pt,spacing:7.98pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:7.98pt,spacing:7.98pt)
  let endnotes(include-manual:true)=if include-manual{section(local([Notes],[Nota]),s("notes"))}
  let required(t,c)={heading(numbering:none,t);if has(c){c;parbreak()}}
  let title(t,size:11pt)=if has(t){block(width:100%,sticky:true,above:10pt,below:14pt,{set par(first-line-indent:0pt,justify:false,leading:size*0.725,spacing:size*0.725);align(center,text(font:("Times New Roman",)+latin-serif,size:size,weight:"bold",t))})}
  let titlepart()={
    title(meta.title)
    if named{
      align(center,{
        set par(first-line-indent:0pt,leading:1.65pt,spacing:3pt,justify:false)
        for a in authors{
          block(text(size:11pt,weight:"bold",[#a.name#if a==primary{super[\*]}#if aff(a).len()>0{super(aff(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}]))
        }
        for (i,u) in units.enumerate(){parbreak();[#super(str(i+1)) #u]}
        for a in authors{
          if has(a.at("orcid",default:"")){parbreak();[#a.name: ORCID #link(if a.orcid.starts-with("https://"){a.orcid}else{"https://orcid.org/"+a.orcid},a.orcid)]}
          if has(a.at("email",default:"")){
            parbreak()
            if aff(a).len()>0{super(aff(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}
            link("mailto:"+a.email,a.email)
          }
        }
        if has(g("postal_address")){parbreak();g("postal_address")}
        if has(g("present_address")){parbreak();if mode=="title-page"{[#local([Present address],[Alamat semasa])#footnote(numbering:"*",g("present_address"))]}else{g("present_address")}}
        if has(s("correspondence")){parbreak();s("correspondence")}
        if has(s("author-note")){parbreak();s("author-note")}
      })
    }
  }
  let abst(c,keys,malay:false)=if has(c) or has(keys){
    if has(c){
      block(width:100%,above:10pt,sticky:true,align(center,strong(if malay{[ABSTRAK]}else{[ABSTRACT]})))
      block(width:100%,{
        set text(lang:if malay{"ms"}else{"en"})
        set par(first-line-indent:0pt,leading:7.98pt,spacing:7.98pt)
        c
      })
    }
    if has(keys){block(width:100%,above:9pt,below:12pt,[#strong(if malay{[Kata Kunci:]}else{[Keywords:]}) #keys])}
  }
  if mode=="title-page"{titlepart();endnotes(include-manual:false)}
  else{
    titlepart()
    let native=if ms{combine(s("abstract"),s("abstract-ms"))}else{combine(s("abstract"),s("abstract-en"))}
    let translated=if ms{s("abstract-en")}else{s("abstract-ms")}
    let keys=meta.keywords_list.join("; ")
    let keys2=if ms{meta.keywords_en_list.join("; ")}else{g("keywords_ms")}
    abst(native,keys,malay:ms)
    let translated-title=if ms{g("title_en")}else{g("title_ms")}
    if has(translated-title){title(translated-title,size:11pt)}
    abst(translated,keys2,malay:not ms)
    if has(s("body")){oni-run-in-headings(s("body"))}
    s("tables")
    s("figures")
    section(local([Compliance with Ethical Standards],[Pematuhan Piawaian Etika]),fin("ethics-statement"))
    section(local([Informed Consent],[Persetujuan Termaklum]),fin("consent"))
    if named{section(local([Acknowledgements],[Penghargaan]),s("acknowledgements"));section(local([Funding],[Pembiayaan]),s("funding"))}
    required(local([Conflict of Interest],[Konflik Kepentingan]),fin("competing-interests"))
    required(local([Data Availability Statement],[Pernyataan Ketersediaan Data]),fin("data-availability"))
    required(local([Authors’ Contributions],[Sumbangan Pengarang]),fin("author-contributions"))
    section(local([Declaration of Generative AI Use],[Pengisytiharan Penggunaan AI Generatif]),fin("ai-disclosure"))
    endnotes()
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,local([References],[Rujukan]))
      if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:7.98pt,entry-spacing:7.98pt,hanging-indent:.5in)}else{s("bib_manual")}
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:local([Appendix],[Lampiran]))
      set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
      set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
      show heading.where(level:1):h=>{
        for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
        block(width:100%,sticky:true,above:19pt,below:7.98pt,context align(center,strong([#local([Appendix],[Lampiran]) #counter(heading).display("A") #h.body])))
      }
      oni-run-in-headings(s("appendix"))
    }
  }
}
