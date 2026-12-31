#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let sl=meta.lang_code=="sl"
  let mode=meta.at("export_part",default:"manuscript")
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let abs-sl=if sl{(s("abstract"),s("abstract-sl")).filter(has).join([ ])}else{s("abstract-sl")}
  let abs-en=if sl{s("abstract-en")}else{(s("abstract"),s("abstract-en")).filter(has).join([ ])}
  let kw-sl=if sl{meta.keywords_list.join(", ")}else{meta.at("translated_keywords",default:"")}
  let kw-en=if sl{meta.at("translated_keywords",default:"")}else{meta.keywords_list.join(", ")}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:if sl{"sl"}else{"en"},top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:18pt,below:8.7pt)
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show quote.where(block:true):set text(style:"italic")
  show quote.where(block:true):set block(inset:(left:10mm,right:10mm))
  show figure.where(kind:image):set figure(supplement:if sl{[Slika]}else{[Figure]})
  show figure.where(kind:table):set figure(supplement:if sl{[Tabela]}else{[Table]})
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%,sticky:true,above:6pt,below:6pt)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let sec(en,sv,k)=if has(s(k)){heading(level:1,if sl{sv}else{en});s(k)}
  let title()=block(width:100%,below:12pt,sticky:true,text(weight:"bold",meta.title))
  let title-page()={
    title()
    for a in au{
      block(width:100%,{
        a.name
        if has(a.at("affiliation",default:"")){parbreak();a.affiliation}
        if has(a.at("email",default:"")){parbreak();a.email}
      })
    }
    if named{
      for (k,en,sv) in (("author_title","Academic title","Strokovni naziv"),("address","Postal address","Poštni naslov"),("phone","Telephone","Telefon")){
        if has(meta.at(k,default:"")){block(width:100%,[#strong(if sl{sv}else{en}): #meta.at(k)])}
      }
      sec("Author's declaration","Izjava avtorja","submission-declaration")
    }
  }
  let abst(a,k,al,kl)={
    if has(a){heading(numbering:none,al);a}
    if has(k){block(width:100%,[#strong(kl): #k])}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    let ap(..ns)=[#(if sl{"Priloga"}else{"Appendix"}) #numbering("A.1",..ns.pos())]
    set heading(numbering:ap)
    let n(i)=[#numbering("A",counter(heading).get().first())#i]
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:i=>[(#n(i))])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    s("appendix")
  }
  let narrative()={
    if sl{abst(abs-sl,kw-sl,"Povzetek","Ključne besede");abst(abs-en,kw-en,"Abstract","Keywords")}
    else{abst(abs-en,kw-en,"Abstract","Keywords");abst(abs-sl,kw-sl,"Povzetek","Ključne besede")}
    sec("Introduction","Uvod","introduction")
    s("body")
    sec("Conclusions","Sklep","conclusion")
    sec("Data availability","Dostopnost podatkov","data-availability")
    sec("Declaration of AI use","Izjava o uporabi umetne inteligence","ai-declaration")
    if named{sec("Acknowledgements","Zahvala","acknowledgements");sec("Funding","Financiranje","funding")}
    sec("References","Literatura","bibliography")
    s("tables")
    s("figures")
    appendix()
  }
  let record(f)=context{
    if f.kind in (image,table){
      let p=oni-parts(f)
      if p!=none{
        pdf.artifact([#metadata((kind:f.kind,number:p.number,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<attachment-object>])
      }
    }else{f}
  }
  let record-table(t)=pdf.artifact([#metadata((kind:table,number:none,body:t,title:none,translated:none,note:none,footnotes:none))<attachment-object>])
  let collect()={
    show figure:record
    show table:record-table
    show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
    show selector(list).or(enum).or(parbreak).or(line).or(rect):none
    pdf.artifact(narrative())
  }
  set footnote.entry(separator:none) if mode=="attachments"
  show footnote.entry:e=>context if mode!="attachments" or not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let replay()=context{
    for (i,p) in query(<attachment-object>).map(x=>x.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      let cap=if p.number!=none or p.title!=none{[#p.number#if p.number!=none and p.title!=none{[. ]}#p.title]}else{none}
      if p.kind==table{
        if cap!=none{block(width:100%,sticky:true,below:7pt,cap)}
        p.body
      }else{figure(p.body,kind:image,numbering:none,supplement:[],caption:cap,outlined:false)}
      if p.translated!=none{parbreak();p.translated}
      if p.note!=none{parbreak();p.note}
      if p.footnotes!=none{p.footnotes}
    }
  }
  let deferred(f)=context{
    if f.kind in (image,table){
      let p=oni-parts(f)
      if p!=none{
        block(width:100%,above:6pt,below:6pt,if sl{[Mesto v besedilu: #if p.number!=none{p.number}else{[priloga]} (ločena priloga s slikami in tabelami).]}else{[Insert #if p.number!=none{p.number}else{[illustration]} here (export Figures and tables).]})
        record(f)
      }else{f}
    }else{f}
  }
  if mode=="title"{title-page()}
  else if mode=="attachments"{
    title()
    heading(numbering:none,if sl{[Priloge]}else{[Figures and tables]})
    collect()
    counter(footnote).update(0)
    replay()
  }else if mode=="complete"{
    title-page()
    pagebreak(weak:true)
    title()
    narrative()
  }else{
    title()
    show figure:deferred
    show table:t=>pdf.artifact(block(width:100%,above:6pt,below:6pt,if sl{[Mesto v besedilu: tabela (ločena priloga s slikami in tabelami).]}else{[Insert table here (export Figures and tables).]}))
    narrative()
    if named and (has(s("submission-declaration")) or au.len()>0){block(width:100%,if sl{[Podatki o avtorju in izjava sta na ločeni naslovnici.]}else{[Author details and declaration are included in Separate title page.]})}
  }
}
