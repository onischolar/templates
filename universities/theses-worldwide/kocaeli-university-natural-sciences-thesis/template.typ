#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let tr=meta.lang_code=="tr"
  let l(a,b)=if tr{a}else{b}
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let pv(k)=if named{g(k)}else{""}
  let author=if named and has(pv("cover_author")){pv("cover_author")}else if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doctor=g("degree",d:"master")=="doctor"
  let degree=if doctor{[DOKTORA TEZİ]}else{[YÜKSEK LİSANS TEZİ]}
  let dep=g("department")
  let adv=pv("advisor")
  let jury=pv("jury").split(";").map(str.trim).filter(has)
  let up(v)=if tr{upper(v.replace("i","İ").replace("ı","I"))}else{upper(v)}
  let next()=pagebreak(weak:true)
  let foot(n)=context align(center,text(size:12pt,top-edge:12pt,counter(page).display(n)))
  let single=1.8pt
  let lead=8.7pt
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  show: oni-academic-defaults.with(continued:(none,[(Devam)],[(Devam)]),repeat-caption:true)
  show: oni-figures
  set page(paper:"a4",margin:30mm,numbering:none)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  let front(t,outline:true,centered:false)={
    show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
    show heading:set block(width:100%,sticky:true,above:0pt,below:13.8pt)
    show heading.where(level:1):it=>align(if centered{center}else{left},it.body)
    heading(numbering:none,outlined:outline,t)
    v(13.8pt)
  }
  let row(x)=if has(x){x;parbreak()}
  // Ek-1a: the six vertically separated cover entries, all 14 pt bold.
  align(center,{
    set text(size:14pt,top-edge:14pt,weight:"bold")
    [KOCAELİ ÜNİVERSİTESİ \ FEN BİLİMLERİ ENSTİTÜSÜ]
    v(1fr)
    if has(dep){row([#up(dep) ANABİLİM DALI])}
    v(1fr)
    row(degree)
    v(1fr)
    row(up(meta.title))
    v(1fr)
    row(author)
    v(1fr)
    row([KOCAELİ #g("year")])
  })
  next()
  if named and (has(author) or has(adv) or has(s("approval"))){
    align(center,{
      set text(size:14pt,top-edge:14pt,weight:"bold")
      [KOCAELİ ÜNİVERSİTESİ \ FEN BİLİMLERİ ENSTİTÜSÜ]
      v(12mm)
      if has(dep){row([#up(dep) ANABİLİM DALI])}
      v(10mm)
      row(degree)
      v(9mm)
      row(up(meta.title))
      v(8mm)
      row(author)
    })
    v(8mm)
    let sig(role,name,org:"")=if has(name){
      v(6mm)
      grid(columns:(1fr,53mm),column-gutter:4mm,align:left+bottom,[#name \ #role#if has(org){[, #org]}],line(length:53mm,stroke:.5pt))
    }
    sig([Danışman],adv,org:pv("advisor_affiliation"))
    for j in jury{
      let bits=j.split("|").map(str.trim)
      sig([Jüri Üyesi],bits.first(),org:bits.slice(1).join(", "))
    }
    if has(s("approval")){parbreak();s("approval")}
    if has(pv("defense_date")){v(10mm);align(center,strong([Tezin Savunulduğu Tarih: #pv("defense_date")]))}
    next()
  }
  counter(page).update(1)
  set page(numbering:"i",footer:foot("i"))
  let dotted(k)=if has(pv(k)){pv(k)}else{[…………]}
  let boxcheck(k,v)=[#box(width:9pt,height:9pt,stroke:.5pt,inset:0pt,if pv(k)==v{rect(width:7pt,height:7pt,fill:black,stroke:none)})]
  let sign()={v(41.4pt);align(right,[#line(length:40mm) \ (İmza) \ #author])}
  if named and (has(author) or has(s("declaration"))){
    front([ETİK BEYAN, ARAŞTIRMA FONU DESTEĞİ VE YAPAY ZEKA (YZ) KULLANIMI BEYANI])
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:true)
    strong[Etik Beyan]
    parbreak()
    [Kocaeli Üniversitesi Fen Bilimleri Enstitüsü tez yazım kurallarına uygun olarak hazırladığım bu tez çalışmasında,]
    parbreak()
    for t in ([Bu tezin bana ait, özgün bir çalışma olduğunu,],[Çalışmamın hazırlık, veri toplama, analiz ve bilgilerin sunumu olmak üzere tüm aşamalarında bilimsel etik ilke ve kurallara uygun davrandığımı,],[Bu çalışma kapsamında elde edilen tüm veri ve bilgiler için kaynak gösterdiğimi ve bu kaynaklara kaynakçada yer verdiğimi,],[Bu çalışmanın Kocaeli Üniversitesi’nin abone olduğu intihal yazılım programı kullanılarak Fen Bilimleri Enstitüsü'nün belirlemiş olduğu ölçütlere uygun olduğunu,],[Kullanılan verilerde herhangi bir tahrifat yapmadığımı,],[Tezin herhangi bir bölümünü bu üniversite veya başka bir üniversitede başka bir tez çalışması olarak sunmadığımı,]){[– #t];parbreak()}
    [beyan ederim.]
    parbreak()
    strong[Araştırma Fonu Desteği Beyanı]
    parbreak()
    [#boxcheck("funding_support","none") Bu tez çalışmasının herhangi bir aşaması hiçbir kurum/kuruluş tarafından maddi/alt yapı desteği ile desteklenmemiştir.]
    parbreak()
    [#boxcheck("funding_support","yes") Bu tez çalışması kapsamında üretilen veri ve bilgiler #dotted("funding") tarafından #dotted("funding_number") no’lu proje kapsamında maddi/alt yapı desteği alınarak gerçekleştirilmiştir.]
    parbreak()
    strong[Yapay Zekâ (YZ) Kullanımı Beyanı]
    parbreak()
    [#boxcheck("ai_used","none") Bu tez çalışmasının herhangi bir aşamasında hiçbir YZ aracından faydalanılmamıştır.]
    parbreak()
    [#boxcheck("ai_used","yes") Bu tez çalışmasında, #dotted("ai_date") tarihinde, #dotted("ai_purpose") amacıyla #dotted("ai_tool") YZ aracı/araçları yardımcı bir araç olarak kullanılmıştır. Bu YZ aracı kullandıktan sonra, içerik tarafımca bilimsel, hukuki ve etik ilkeler gözetilerek kontrol edilmiş ve düzenlenmiştir.]
    parbreak()
    [İlerleyen süreçte, çalışmamla ilgili yaptığım bu beyana aykırı bir durumun saptanması durumunda, ortaya çıkacak tüm etik ve hukuki sonuçları kabul ettiğimi bildiririm.]
    if has(s("declaration")){parbreak();s("declaration")}
    sign()
    next()
  }
  if named and (has(author) or has(s("copyright"))){
    front([YAYIMLAMA VE FİKRİ MÜLKİYET HAKLARI],centered:true)
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:true)
    [Fen Bilimleri Enstitüsü tarafından onaylanan lisansüstü tezimin tamamını veya herhangi bir kısmını, basılı ve elektronik formatta arşivleme ve aşağıda belirtilen koşullarla kullanıma açma izninin Kocaeli Üniversitesi’ne verdiğimi beyan ederim. Bu izinle Üniversiteye verilen kullanım hakları dışındaki tüm fikri mülkiyet haklarım bende kalacak, tezimin tamamının ya da bir bölümünün gelecekteki çalışmalarda (makale, kitap, lisans ve patent vb.) kullanımı bana ait olacaktır.]
    parbreak()
    [Tezin kendi özgün çalışmam olduğunu, başkalarının haklarını ihlal etmediğimi ve tezimin tek yetkili sahibi olduğumu beyan ve taahhüt ederim. Tezimde yer alan telif hakkı bulunan ve sahiplerinden yazılı izin alınarak kullanılması zorunlu metinlerin yazılı izin alınarak kullandığımı ve istenildiğinde suretlerini Üniversiteye teslim etmeyi taahhüt ederim.]
    parbreak()
    [Yükseköğretim kurulu tarafından yayınlanan “Lisansüstü Tezlerin Elektronik Ortamda Toplanması, Düzenlenmesi ve Erişime Açılmasına İlişkin Yönerge” kapsamında tezim aşağıda belirtilen koşullar haricinde YÖK Ulusal Tez Merkezi/Kocaeli Üniversitesi Kütüphaneleri Açık Erişim Sisteminde erişime açılır.]
    parbreak()
    [#boxcheck("access_status","two") Enstitü yönetim kurulu kararı ile tezimin erişime açılması mezuniyet tarihinden itibaren 2 yıl ertelenmiştir.]
    parbreak()
    [#boxcheck("access_status","six") Enstitü yönetim kurulu gerekçeli kararı ile tezimin erişime açılması mezuniyet tarihinden itibaren 6 ay ertelenmiştir.]
    parbreak()
    [#boxcheck("access_status","open") Tezim ile ilgili gizlilik kararı verilmemiştir.]
    if has(s("copyright")){parbreak();s("copyright")}
    sign()
    next()
  }
  if named and (has(s("preface")) or has(s("acknowledgements"))){
    front(l([ÖNSÖZ VE TEŞEKKÜR],[PREFACE AND ACKNOWLEDGEMENTS]))
    set par(justify:true,leading:single,spacing:single)
    s("preface");if has(s("acknowledgements")){parbreak();s("acknowledgements")}
    next()
  }
  if has(s("body")){
    front(l([İÇİNDEKİLER],[CONTENTS]),outline:false)
    set par(leading:single,spacing:single)
    show outline.entry.where(level:1):it=>context{
      let el=it.element
      if el.numbering!=none{
        let loc=el.location()
        let n=counter(heading).at(loc)
        let appendix=el.supplement==l([Ek],[Appendix])
        let prefix=if appendix{[#l([Ek-],[Appendix ])#numbering("A",n.first()):]}else{numbering(el.numbering,..n)}
        let t=if appendix{el.body}else if el.body.func()==text{up(el.body.text)}else{upper(el.body)}
        link(loc,it.indented(prefix,[#t #box(width:1fr,repeat[.]) #it.page()]))
      }else{it}
    }
    outline(title:none,depth:4,indent:5mm)
    next()
  }
  let listing(t,target)=context if query(target).len()>0{front(t);set par(leading:single,spacing:single);outline(title:none,target:target);next()}
  listing(l([ŞEKİLLER DİZİNİ],[LIST OF FIGURES]),figure.where(kind:image))
  listing(l([TABLOLAR DİZİNİ],[LIST OF TABLES]),figure.where(kind:table))
  if has(s("symbols")) or has(s("abbreviations")){
    front(l([SİMGELER VE KISALTMALAR DİZİNİ],[INDEX OF SYMBOLS AND ABBREVIATIONS]))
    s("symbols");if has(s("abbreviations")){parbreak();s("abbreviations")}
    next()
  }
  let join(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let at=if tr{join(s("abstract"),s("abstract-tr"))}else{s("abstract-tr")}
  let ae=if tr{s("abstract-en")}else{join(s("abstract"),s("abstract-en"))}
  let abs(c,ist)=if has(c){
    set text(lang:if ist{"tr"}else{"en"})
    let ti=if ist==tr{meta.title}else{g("title_other")}
    if has(ti){block(width:100%,below:13.8pt,strong(if ist{upper(ti.replace("i","İ").replace("ı","I"))}else{upper(ti)}))}
    front(if ist{[ÖZET]}else{[ABSTRACT]})
    set par(justify:true,leading:single,spacing:single)
    c
    let kw=if ist==tr{meta.keywords_list.join(", ")}else{g("keywords_other")}
    if has(kw){parbreak();[#strong(if ist{[Anahtar Kelimeler:]}else{[Keywords:]}) #kw.]}
    if has(g("ethics_number")){parbreak();[#if ist{[Etik kurul izin no:]}else{[Ethics approval no:]} #g("ethics_number")]}
    next()
  }
  abs(at,true);abs(ae,false)
  counter(page).update(1)
  set page(numbering:"1",footer:foot("1"))
  set par(first-line-indent:0pt,leading:lead,spacing:20.7pt,justify:true)
  set heading(numbering:"1.1.",supplement:l([Bölüm],[Chapter]))
  show heading:set text(size:12pt,top-edge:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:20.7pt,below:20.7pt)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show heading.where(level:1):it=>{
    next()
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    context [#if it.numbering!=none{counter(heading).display(it.numbering);[ ]} #if it.body.func()==text{up(it.body.text)}else{upper(it.body)}]
  }
  show heading.where(level:5):set heading(numbering:none)
  set figure(numbering:n=>numbering("1.1",calc.max(counter(heading).get().first(),1),n),gap:13.8pt)
  show figure.where(kind:table):set figure(supplement:l([Tablo],[Table]))
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure:set block(above:12pt,below:13.8pt)
  show figure.caption:set text(size:12pt,top-edge:12pt)
  show figure.caption:set par(leading:single,spacing:single,first-line-indent:0pt,justify:true)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(center,grid(columns:(auto,),align:left,[#it.supplement #it.counter.display(it.numbering). #it.body])))
  set table(inset:4pt,align:left+top)
  show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
  set math.equation(numbering:n=>[(#numbering("1.1",calc.max(counter(heading).get().first(),1),n))])
  show math.equation:set block(above:12pt,below:12pt)
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:true)
  s("body");s("figures");s("tables")
  if has(s("bibliography")) or has(s("bib_manual")){
    next();front(l([KAYNAKLAR],[REFERENCES]))
    set par(first-line-indent:0pt,leading:single,spacing:single)
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:single,entry-spacing:13.8pt,hanging-indent:10mm)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    align(center+horizon,front(l([EKLER],[APPENDICES]),centered:true))
    next()
    counter(heading).update(0)
    set par(leading:single,spacing:single)
    set heading(numbering:"A.1",supplement:l([Ek],[Appendix]),outlined:false)
    show heading.where(level:1):it=>{
      next()
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context [#l([Ek-],[Appendix ])#counter(heading).display("A"): #it.body]
    }
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    s("appendix")
  }
  if named and has(s("ethics-decision")){next();front(l([ETİK KURUL ONAYI],[ETHICS APPROVAL]));s("ethics-decision")}
  if named and has(s("publications")){next();front(l([KİŞİSEL YAYIN VE ESERLER],[PERSONAL PUBLICATIONS]));set par(leading:single,spacing:single);s("publications")}
  if named and has(s("vita")){next();front(l([ÖZGEÇMİŞ],[CURRICULUM VITAE]));set par(leading:single,spacing:single);s("vita")}
}
