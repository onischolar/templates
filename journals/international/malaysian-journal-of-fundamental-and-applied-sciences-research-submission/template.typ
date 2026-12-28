#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let ms=meta.lang_code=="ms"
  let l(m,e)=if ms{m}else{e}
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let part=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let eq=if named and has(g("corresponding_email")){g("corresponding_email")}else if named{authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).join("; ")}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1")
  set text(font:("Arial",)+latin-sans,size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(leading:1.35pt,spacing:5pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none,supplement:l([Bahagian],[Section]))
  show heading:set text(weight:"bold",size:11pt,top-edge:11pt)
  show heading:set block(width:100%,sticky:true,above:12pt,below:6pt)
  show heading.where(level:2):set text(size:10pt,top-edge:10pt)
  show heading.where(level:3):set text(size:9pt,top-edge:9pt,style:"italic")
  show heading.where(level:4):set text(size:9pt,top-edge:9pt,style:"italic")
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.caption:set text(size:9pt,top-edge:9pt)
  show figure.caption:set par(leading:1.35pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,[#if it.numbering!=none{strong([#it.supplement #it.counter.display(it.numbering).]);h(.3em)}#it.body])
  show figure.where(kind:table):set figure(supplement:l([Jadual],[Table]))
  show figure.where(kind:image):set figure(supplement:l([Rajah],[Figure]))
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:1.35pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt,top-edge:8pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt)
  let sub(t)=heading(numbering:none,t)
  let section(t,k)=if has(s(k)){sub(t);s(k);parbreak()}
  let label-type=(
    research:l([Artikel Penyelidikan],[Research Article]),
    review:l([Artikel Ulasan],[Review Article]),
    short:l([Komunikasi Ringkas],[Short Communication]),
    commentary:l([Ulasan Saintifik],[Scientific Commentary]),
  ).at(g("article_type",d:"research"),default:l([Artikel Penyelidikan],[Research Article]))
  let titlepart()={
    text(size:10pt,weight:"bold",top-edge:10pt,label-type)
    parbreak()
    block(width:100%,sticky:true,below:8pt,text(size:19pt,top-edge:19pt,weight:"bold",meta.title))
    if authors.len()>0{
      text(size:11pt,top-edge:11pt,weight:"bold",authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join(", "))
      parbreak()
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
    }
    if has(eq){[#strong(l([Emel Pengarang Koresponden:],[*For correspondence:*])) #eq];parbreak()}
  }
  let explicit=s(if ms{"abstract-ms"}else{"abstract-en"})
  let main=if has(s("abstract")) and has(explicit) and explicit!=s("abstract"){s("abstract")+parbreak()+explicit}else if has(s("abstract")){s("abstract")}else{explicit}
  let other=s(if ms{"abstract-en"}else{"abstract-ms"})
  let words=meta.keywords_list.join(", ")
  let abs(t,c,kw,ks,lang)=if has(c) or has(ks){
    set text(lang:lang)
    sub(t)
    c
    if has(ks){parbreak();[#strong(kw): #ks]}
    parbreak()
  }
  let ga()={
    set figure(numbering:none)
    show image:set image(width:80mm,height:40mm,fit:"contain")
    s("graphical-abstract")
  }
  let contributions()=if named and has(s("author-contributions")){section(l([Sumbangan Pengarang],[Author Contributions]),"author-contributions")}
  let declaration(t,k,blind)={
    let c=if named{s(k)}else{g(blind)}
    if has(c){sub(t);c;parbreak()}
  }
  if part=="graphical-abstract"{
    sub(l([Abstrak Grafik],[Graphical Abstract]))
    ga()
  }else if part=="contributions"{
    titlepart()
    contributions()
  }else{
    titlepart()
    abs([Abstract],if ms{other}else{main},[Keywords],if ms{g("keywords_other")}else{words},"en")
    abs([Abstrak],if ms{main}else{other},[Kata kunci],if ms{words}else{g("keywords_other")},"ms")
    s("body");s("figures");s("tables")
    if named{section(l([Penghargaan],[Acknowledgment]),"acknowledgements");section(l([Pembiayaan],[Funding]),"funding")}
    declaration(l([Konflik Kepentingan],[Conflicts of Interest]),"conflicts-of-interest","blind_conflict_statement")
    declaration(l([Etika],[Ethics Approval]),"ethics","blind_ethics_statement")
    declaration(l([Ketersediaan Data],[Data Availability]),"data-availability","blind_data_statement")
    if named and has(s("author-contributions")){
      if part=="complete"{contributions()}else{block(text(style:"italic",l([Sumbangan pengarang dihantar berasingan. Pilih Sumbangan Pengarang Berasingan dalam pilihan eksport.],[Author contributions are submitted separately. Select “Separate author contributions” under Export file.])))}
    }
    if has(s("bibliography")) or has(s("bib_manual")){
      pagebreak(weak:true)
      sub(l([Rujukan],[References]))
      set par(leading:11.7pt,spacing:11.7pt,first-line-indent:0pt)
      if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:11.7pt,entry-spacing:11.7pt,hanging-indent:15pt)}else{s("bib_manual")}
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:l([Lampiran],[Appendix]))
      show heading.where(level:1):it=>block(width:100%,sticky:true,above:12pt,below:6pt,context [#l([Lampiran],[Appendix]) #counter(heading).display(it.numbering) #it.body])
      set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
      set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
      let reset()={counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)}
      for el in s("appendix").at("children",default:(s("appendix"),)){
        if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{reset()}
        el
      }
    }
    if has(s("graphical-abstract")){
      if part=="complete"{pagebreak(weak:true);sub(l([Abstrak Grafik],[Graphical Abstract]));ga()}else{
        block(text(style:"italic",l([Abstrak grafik dihantar berasingan. Pilih Abstrak Grafik Berasingan dalam pilihan eksport.],[The graphical abstract is submitted separately. Select “Separate graphical abstract” under Export file.])))
      }
    }
  }
}
