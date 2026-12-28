#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let tr=meta.lang_code=="tr"
  let t(a,b)=if tr {a}else{b}
  show: oni-academic-defaults.with(continued:(none,t("(Devamı)","(Continued)"),t("(Devamı)","(Continued)")),repeat-caption:true,table-align:left)
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let p(k)=if meta.is_blind {""}else{g(k)}
  let author=if not meta.is_blind and meta.authors.len()>0 {meta.authors.first().name}else{""}
  let doctorate=g("degree",d:"master")=="doctor"
  let degree=t(if doctorate{[Doktora Tezi]}else{[Yüksek Lisans Tezi]},if doctorate{[Doctoral Dissertation]}else{[Master's Thesis]})
  let school=t([Eskişehir Teknik Üniversitesi],[Eskişehir Technical University])
  let inst=t([Lisansüstü Eğitim Enstitüsü],[Institute of Graduate Programs])
  let lead=8.7pt
  let single=1.8pt
  let pitch=20.7pt
  let next()=pagebreak(weak:true)
  let up(x)=if tr {upper(x.replace("i","İ").replace("ı","I"))}else{upper(x)}
  let label(c,v)=if has(v){[#c #v];parbreak()}
  let jury=(p("advisor"),p("jury1"),p("jury2"),p("jury3"),p("jury4")).filter(has)
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:meta.lang_code,fill:black)
  set par(first-line-indent:(amount:1cm,all:true),leading:lead,spacing:lead,justify:true)
  set page(paper:"a4",margin:(left:35mm,right:25mm,top:30mm,bottom:25mm),numbering:"i",footer:[])
  let front(c,listed:true)={
    show heading:set text(size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:single,spacing:single)
    show heading:set block(width:100%,sticky:true,above:0pt,below:pitch)
    show heading:set align(center)
    heading(numbering:none,level:1,outlined:listed,c)
  }
  // For the PDF requested by the Institute, the first page is the inside cover.
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(center,{
      front(t([BAŞLIK SAYFASI],[TITLE PAGE]))
      v(10mm)
      up(meta.title)
      v(1fr)
      author
      v(.4fr)
      degree
      if has(g("discipline")){parbreak();g("discipline")}
      if has(g("programme")){parbreak();g("programme")}
      v(.4fr)
      label(t([Danışman:],[Supervisor:]),p("advisor"))
      label(t([İkinci Danışman:],[Co-Supervisor:]),p("coadvisor"))
      v(1fr)
      [Eskişehir]
      parbreak()
      school
      parbreak()
      inst
      parbreak()
      g("date")
      if has(s("funding")) and not meta.is_blind {v(4mm);s("funding")}
    })
  }
  next()
  if not meta.is_blind {
    {
      set par(first-line-indent:0pt,leading:single,spacing:6pt,justify:true)
      front(t([JÜRİ VE ENSTİTÜ ONAYI],[FINAL APPROVAL FOR THESIS]))
      if has(s("approval")){s("approval")}else{
        [#if has(author){author} #t([tarafından hazırlanan],[— thesis submitted:]) #meta.title]
        parbreak()
        label(t([Savunma tarihi:],[Defense date:]),g("defense_date"))
        [#school — #inst]
      }
      v(6mm)
      grid(columns:(40mm,1fr,38mm),column-gutter:4mm,row-gutter:5mm,align:left+top,
        strong(t([Jüri Üyeleri],[Jury members])),strong(t([Unvan Adı Soyadı],[Title, name and surname])),strong(t([İmza],[Signature])),
        ..jury.enumerate().map(((i,j))=>(block(height:12mm,if i==0 {t([Üye (Tez Danışmanı)],[Member (Supervisor)])}else{t([Üye],[Member])}),j,align(center,line(length:30mm)))).flatten())
      v(12mm)
      align(right,line(length:50mm))
      align(right,p("director"))
      align(right,t([Lisansüstü Eğitim Enstitüsü Müdürü],[Director of the Institute of Graduate Programs]))
      align(right,g("defense_date"))
    }
    next()
  }
  counter(page).update(if meta.is_blind{2}else{3})
  set page(numbering:"i",footer:context align(center,text(size:11pt,counter(page).display("i"))),footer-descent:50%)
  if not meta.is_blind {
    front(t([DANIŞMAN ONAYI],[SUPERVISOR APPROVAL]))
    if has(s("supervisor-approval")){s("supervisor-approval")}else{
      [#t([Danışmanlığını yürüttüğüm],[The candidate whom I supervise,]) #author #t([, başlıklı tez çalışmasını tamamlamıştır:],[, has completed the thesis titled:]) #meta.title. #t([Hazırlamış olduğu tez tarafımca incelenmiş ve öğrencinin tez savunma sınavına alınması bilimsel ve etik açıdan uygun görülmüştür.],[The work has been examined and found scientifically and ethically appropriate for the student to proceed to the thesis defense.])]
    }
    v(15mm)
    align(right,line(length:55mm))
    align(right,t([Tez Danışmanı],[Thesis Supervisor]))
    align(right,p("advisor"))
    next()
  }
  let abs(c,turkish,title,keys)=if has(c) {
    set text(lang:if turkish{"tr"}else{"en"})
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    front(if turkish{[ÖZET]}else{[ABSTRACT]})
    align(center,{
      if has(title){strong(if turkish {upper(title.replace("i","İ").replace("ı","I"))} else {upper(title)});parbreak()}
      if has(author){author;parbreak()}
      let dep=if tr==turkish{g("discipline")}else{g("discipline_translated")}
      let prog=if tr==turkish{g("programme")}else{g("programme_translated")}
      if has(dep){if turkish{[#dep Anabilim Dalı]}else{[Department of #dep]};parbreak()}
      if has(prog){if turkish{[#prog Bilim Dalı]}else{[Programme in #prog]};parbreak()}
      [#if turkish{[Eskişehir Teknik Üniversitesi, Lisansüstü Eğitim Enstitüsü]}else{[Eskişehir Technical University, Institute of Graduate Programs]} #g("date")]
      parbreak()
      label(if turkish{[Danışman:]}else{[Supervisor:]},p("advisor"))
      label(if turkish{[İkinci Danışman:]}else{[Co-Supervisor:]},p("coadvisor"))
    })
    v(lead)
    block({set par(justify:true,first-line-indent:(amount:1cm,all:true));c})
    if has(keys){parbreak();[#strong(if turkish{[Anahtar Sözcükler:]}else{[Keywords:]}) #keys]}
    next()
  }
  let both=s("abstract")
  let second=if tr{s("abstract-en")}else{s("abstract-tr")}
  let same=if tr{s("abstract-tr")}else{s("abstract-en")}
  let primary=if has(both) and has(same){[#both#parbreak()#same]}else if has(both){both}else{same}
  let keys=meta.at("keywords_list",default:()).join(", ")
  let keys2=if has(g("translated_keywords")){g("translated_keywords")}else{meta.at("keywords_en_list",default:()).join(", ")}
  if tr {
    abs(primary,true,meta.title,keys)
    abs(second,false,g("translated_title"),keys2)
  } else {
    abs(primary,false,meta.title,keys)
    abs(second,true,g("translated_title"),keys2)
  }
  if has(s("acknowledgements")) and not meta.is_blind {front(t([TEŞEKKÜR],[ACKNOWLEDGEMENTS]));s("acknowledgements");parbreak();align(right,author);align(right,g("defense_date"));next()}
  if not meta.is_blind and (has(author) or has(s("declaration"))) {
    front(t([ETİK İLKE VE KURALLARA UYGUNLUK BEYANNAMESİ],[DECLARATION OF COMPLIANCE WITH ETHICAL PRINCIPLES AND RULES]))
    if has(s("declaration")){s("declaration")}else{
      t([Bu tezin bana ait, özgün bir çalışma olduğunu; çalışmamın hazırlık, veri toplama, analiz ve bilgilerin sunumu olmak üzere tüm aşamalarında bilimsel etik ve kurallara uygun davrandığımı; elde edilen veri ve bilgilerin kaynaklarına kaynakçada yer verdiğimi beyan ederim. Beyanıma aykırı bir durumun saptanması durumunda ortaya çıkacak ahlaki ve hukuki sonuçları kabul ederim.],[I declare that this thesis is my own original work, that I have followed scientific ethical principles in its preparation, data collection, analysis and presentation, and acknowledged the sources used. Should a case contrary to this declaration be identified, I accept the relevant ethical and legal consequences.])
    }
    v(15mm)
    align(right,line(length:55mm))
    align(right,author)
    next()
  }
  front(t([İÇİNDEKİLER],[CONTENTS]))
  {
    set par(first-line-indent:0pt,leading:single,spacing:5pt,justify:false)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:if e.level==1{5pt}else{0pt},inset:(left:(e.level - 1)*6mm),grid(columns:(1fr,auto),column-gutter:8pt,align:(left+top,right+top),[#if e.element.supplement==t([Ek],[Appendix]){t([EK-],[APPENDIX ])}#e.prefix() #e.body()],if e.element.supplement==t([Ek],[Appendix]){[]}else{e.page()})))
    outline(title:none,depth:4)
  }
  next()
  let listing(c,target)=context if query(target).len()>0 {
    front(c)
    set par(first-line-indent:0pt,leading:single,spacing:5pt,justify:false)
    outline(title:none,target:target)
    next()
  }
  listing(t([TABLOLAR DİZİNİ],[LIST OF TABLES]),figure.where(kind:table))
  listing(t([ŞEKİLLER DİZİNİ],[LIST OF FIGURES]),figure.where(kind:image))
  if has(s("symbols")) or has(s("abbreviations")) {
    front(t([SİMGELER VE KISALTMALAR DİZİNİ],[GLOSSARY OF SYMBOLS AND ABBREVIATIONS]))
    s("symbols")
    parbreak()
    s("abbreviations")
    next()
  }
  counter(page).update(1)
  set page(numbering:"1",footer:context align(center,text(size:11pt,counter(page).display("1"))))
  counter(heading).update(0)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show heading:set block(width:100%,sticky:true,above:pitch,below:3pt)
  show heading.where(level:1):h=>block(width:100%,sticky:true,if h.numbering==none {align(center,h.body)} else {context [#counter(heading).display(h.numbering) #if h.body.func()==text {up(h.body.text)}else{upper(h.body)}]})
  show heading.where(level:1):set block(above:0pt)
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set heading(numbering:none,outlined:false)
  show heading.where(level:6):set heading(numbering:none,outlined:false)
  show heading.where(level:5):set text(style:"italic")
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
  show figure.where(kind:image):set figure(supplement:t([Şekil],[Figure]))
  show figure.where(kind:table):set figure(supplement:t([Tablo],[Table]))
  show figure.caption:set text(size:10pt,top-edge:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  show figure.caption.where(position:top):set align(left)
  show figure.caption.where(position:bottom):set align(center)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(if c.kind==table{left}else{center},[#strong[#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering).]}] #emph(c.body)]))
  show figure:set block(above:pitch,below:pitch)
  set table(align:left+top)
  show table.cell:set text(size:10pt,top-edge:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set footnote.entry(separator:line(length:40mm))
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
  let chapters(b) = {
    let out = ()
    let h = none
    let pre = ()
    let rest = ()
    let blank(x) = x in ([], [ ]) or x.func() == parbreak
    for x in b.at("children", default: (b,)) {
      if x.func() == heading and x.fields().at("depth", default: x.fields().at("level", default: 1)) == 1 {
        let last = rest.enumerate().filter(q => not blank(q.last())).last(default: none)
        let marks = if last != none and last.last().func() == (context []).func() { rest.slice(last.first()) } else { () }
        if marks.len() > 0 { rest = rest.slice(0, last.first()) }
        if h != none or rest.any(x => not blank(x)) { out.push((h, pre, rest)) }
        h = x
        pre = marks
        rest = ()
      } else { rest.push(x) }
    }
    if h != none or rest.len() > 0 { out.push((h, pre, rest)) }
    out
  }

  if has(s("body")){
    for (i,(h,pre,body)) in chapters(s("body")).enumerate(){
      if h!=none {
        if i>0{next()}
        reset()
        pre.join()
        h
      }
      body.join()
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    front(t([KAYNAKÇA],[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:10mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    set page(numbering:none,footer:[])
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:t([Ek],[Appendix]))
    show heading.where(level:1):h=>block(width:100%,sticky:true,if h.numbering==none {align(center,h.body)} else {context [#t([EK-],[APPENDIX ])#counter(heading).display(h.numbering) #h.body]})
    set figure(numbering:n=>[E.#counter(heading).get().first().#n])
    set math.equation(numbering:n=>[(E.#counter(heading).get().first().#n)])
    for (i,(h,pre,c)) in chapters(s("appendix")).enumerate(){
      if i>0{next()}
      reset()
      pre.join()
      if h==none{heading(level:1,[])}else{h}
      c.join()
    }
  }
  if has(s("biography")) and not meta.is_blind {
    next()
    set page(numbering:none,footer:[])
    front(t([ÖZGEÇMİŞ],[CURRICULUM VITAE]),listed:false)
    s("biography")
  }
}
