#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let g(k,d:"")=str(meta.at(k,default:d))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let fresh=g("edition",d:"old")=="new"
  let ordinal=not fresh or g("chapter_style",d:"ordinal")=="ordinal"
  let double=fresh and g("print_mode",d:"single")=="double"
  let phd=g("degree_type",d:"master")=="doctor"
  let degree=if phd{"Doktora Tezi"}else{"Yüksek Lisans Tezi"}
  let print=g("version",d:"electronic")=="paper"
  let up(x)=upper(x.replace("i","İ").replace("ı","I"))
  let upc(c)=if c.has("text"){up(c.text)}else if c.has("children"){c.children.map(upc).join()}else{upper(c)}
  let plain(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join()}else{""}
  let titlecase(c)=if c.has("text"){c.text.split(" ").map(w=>if w==""{w}else if lower(w) in ("ve","veya","ile","ya","da","de","için","gibi"){lower(w)}else{up(w.clusters().first())+w.clusters().slice(1).join()}).join(" ")}else if c.has("children"){c.children.map(titlecase).join()}else{c}
  let is-intro(c)=up(plain(c)) in ("GİRİŞ","INTRODUCTION","INTRODUCTİON")
  let is-conclusion(c)=up(plain(c)) in ("SONUÇ","SONUÇLAR","SONUÇ VE ÖNERİLER","CONCLUSION","CONCLUSİON")
  let ord(n)=("BİRİNCİ","İKİNCİ","ÜÇÜNCÜ","DÖRDÜNCÜ","BEŞİNCİ","ALTINCI","YEDİNCİ","SEKİZİNCİ","DOKUZUNCU","ONUNCU").at(n - 1,default:str(n)+".")
  let next()=pagebreak(weak:true)
  let notice(when,body)=if when {block(width:100%,above:6pt,below:6pt,body)}
  let lead=8.7pt
  let cl(c,size:12pt,bold:false)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let logo(w)=block(width:w,height:w,align(center+horizon,{ // Supply a legally authorised image in slot:logo.
    show image:set image(width:w,alt:"Akdeniz Üniversitesi")
    set figure(numbering:none,outlined:false)
    show figure:f=>f.body
    if has("logo"){s("logo")}
  }))
  set text(font:latin-serif,size:12pt,lang:"tr",region:"TR",fill:black,top-edge:1em,bottom-edge:0pt)
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  let margins=if fresh{(left:40mm,right:25mm,top:25mm,bottom:25mm)}else{(left:30mm,right:20mm,top:25mm,bottom:20mm)}
  set page(paper:"a4",margin:margins,numbering:none)
  set par(justify:true,leading:lead,spacing:if fresh{lead+6pt}else{lead},first-line-indent:if fresh{0pt}else{(amount:12.5mm,all:true)})
  let oldcover(inner:false)={
    grid(columns:(30mm,1fr,30mm),column-gutter:4pt,align:center+top,logo(30mm),block(width:100%,{
      stack(dir:ttb,spacing:lead,cl([AKDENİZ ÜNİVERSİTESİ]),cl([SOSYAL BİLİMLER ENSTİTÜSÜ]))
    }),logo(30mm))
    place(top+center,dy:160pt,cl(names))
    place(top+center,dy:if inner{273pt}else{294pt},block(width:100%,height:70pt,align(center+horizon,cl(up(meta.title)))))
    if inner and named{place(top+center,dy:410pt,block(width:100%,{cl(underline[Danışman]);cl(g("advisor"));if g("coadvisor")!=""{cl(g("coadvisor"))}}))}
    place(top+center,dy:if inner{536pt}else{474pt},block(width:100%,{cl(g("department"));cl(degree)}))
    place(top+center,dy:659pt,cl([Antalya, #g("year")]))
  }
  let newcover(inner:false)={
    let linepair()={
      let orange=line(length:100%,stroke:(paint:rgb("#F47524"),thickness:1mm))
      if phd{stack(dir:ttb,spacing:2mm,orange,line(length:100%,stroke:(paint:rgb("#1D366A"),thickness:1mm)))}else{orange}
    }
    if not inner{linepair()}
    stack(dir:ttb,spacing:lead,..([T.C.],[AKDENİZ ÜNİVERSİTESİ],[SOSYAL BİLİMLER ENSTİTÜSÜ],up(g("department"))).map(x=>cl(x,bold:true)))
    if not inner{v(lead);align(center,logo(35mm));v(lead)}
    v(if inner{70pt}else{25pt})
    cl(up(meta.title),size:16pt,bold:true)
    v(1fr)
    cl([Öğrencinin])
    cl(names)
    v(32pt)
    cl(up(degree))
    if inner{
      cl(g("program"))
      v(34pt)
      if named{
        cl([DANIŞMAN],bold:true)
        cl(g("advisor"))
        if g("coadvisor")!=""{cl([İKİNCİ DANIŞMAN],bold:true);cl(g("coadvisor"))}
        if has("funding"){v(20pt);align(center,s("funding"))}
      }
    }
    v(1fr)
    for label in (g("year"),[ANTALYA]) {cl(label)}
    if not inner{v(lead);linepair()}
  }
  if fresh{
    {set page(margin:25mm);newcover()}
    next()
    newcover(inner:true)
  }else{oldcover();next();oldcover(inner:true)}
  next()
  if named{
    if has("approval"){s("approval")}else{
      if fresh{cl([JÜRİ ONAYI],bold:true);v(24pt);cl([AKDENİZ ÜNİVERSİTESİ SOSYAL BİLİMLER ENSTİTÜSÜ MÜDÜRLÜĞÜNE,],bold:true)}else{
        cl([T.C.],bold:true);cl([Akdeniz Üniversitesi],bold:true);cl([Sosyal Bilimler Enstitüsü Müdürlüğüne,],bold:true)
      }
      v(24pt)
      if fresh{[Bu çalışma #g("defense_date") tarihinde #g("department") #g("program") Programında #degree olarak kabul edilmiştir.]}else{[#names adlı öğrencinin bu çalışması, jürimiz tarafından #g("department") #g("program") Programı tezi olarak kabul edilmiştir.]}
      v(24pt)
      let members=g("committee").split("\n").filter(x=>x!="")
      {
        set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
        let rows=range(if phd{5}else{3}).map(i=>{
          let f=members.at(i,default:"").split("|")
          let name=if fresh{if i==0{[Tez Danışmanı]}else{[Üye]}}else{if i==0{[Başkan]}else if i==1{[Üye (Danışman)]}else{[Üye]}}
          (name,[:],stack(dir:ttb,spacing:2pt,..f),if print{[(İmza)]}else{[]})
        }).flatten()
        grid(columns:(36mm,4mm,1fr,27mm),column-gutter:2pt,row-gutter:14pt,align:left+top,..rows)
      }
      if not fresh{
        v(24pt)
        block(width:100%,stroke:.6pt,inset:6pt,height:90pt,{set par(first-line-indent:0pt);[Tez Başlığı:];parbreak();meta.title})
        v(14pt)
        [Onay: Yukarıdaki imzaların, adı geçen öğretim üyelerine ait olduğunu onaylarım.]
        v(12pt)
        {set par(first-line-indent:0pt);grid(columns:(43mm,4mm,1fr),align:left+top,[Tez Savunma Tarihi],[:],g("defense_date"),[Mezuniyet Tarihi],[:],g("graduation_date"))}
      }
    }
    next()
    cl(if fresh{[ETİK BEYAN]}else{[AKADEMİK BEYAN]},bold:true)
    v(if fresh{24pt}else{18pt})
    if has("ethics"){s("ethics")}else if fresh{
      [Bu tez çalışmasının kendi çalışmam olduğunu, tezin planlanmasından yazımına kadar bütün safhalarda etik dışı davranışımın olmadığını, bu tezdeki bütün bilgileri akademik ve etik kurallar içinde elde ettiğimi, bu tez çalışmasıyla elde edilmeyen bütün bilgi ve yorumlara kaynak gösterdiğimi ve bu kaynaklara da kaynaklar listesinde yer verdiğimi beyan ederim.]
      v(12pt)
      if g("ai_choice",d:"blank")=="none"{[Bu tez çalışmasında yapay zekâ aracı kullanılmamıştır.]}
    }else{
      [#degree olarak sunduğum “#meta.title” adlı bu çalışmanın, akademik kural ve etik değerlere uygun bir biçimde tarafımca yazıldığını, yararlandığım bütün eserlerin kaynakçada gösterildiğini ve çalışma içerisinde bu eserlere atıf yapıldığını belirtir; bunu şerefimle doğrularım.]
    }
    if fresh and has("ai-declaration"){s("ai-declaration")}
    notice(not fresh and has("ai-declaration") ,[Yapay zekâ beyanı yeni kılavuz sürümünde yer alır. Yeni sürümü seçin.])
    v(32pt)
    align(right,block(width:60mm,{set par(first-line-indent:0pt);g("declaration_date");v(16pt);if print{[(İmza)];v(10pt)};names}))
    next()
    if has("similarity"){
      s("similarity")
      if not fresh and has("report-reason"){parbreak();[Gerekçe: #s("report-reason")]}
    }else{
      if not fresh{
        grid(columns:(23mm,1fr,23mm),align:center+top,logo(23mm),block(width:100%,{cl([T.C.],size:10pt,bold:true);cl([AKDENİZ ÜNİVERSİTESİ],size:10pt,bold:true);cl([SOSYAL BİLİMLER ENSTİTÜSÜ],size:10pt,bold:true)}),logo(23mm))
        v(20pt)
      }
      cl(if fresh{[TEZ ÇALIŞMASI BENZERLİK RAPORU BEYANI]}else{[TEZ ÇALIŞMASI ORİJİNALLİK RAPORU BEYAN BELGESİ]},bold:true)
      v(12pt)
      align(right,g("report_date"))
      {
        set text(size:10pt)
        set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
        set table(stroke:.5pt,inset:3pt,align:left+top)
        table(columns:(55mm,1fr),
          table.cell(colspan:2)[*Öğrenci Bilgileri*],
          [Adı-Soyadı],names,
          [Öğrenci Numarası],g("student_id"),
          [Anabilim Dalı],g("department"),
          [Programı],g("program"),
          table.cell(colspan:2)[*Danışman Öğretim Üyesi Bilgileri*],
          [Unvanı, Adı-Soyadı],g("advisor"),
          [Tezin Başlığı],meta.title,
          table.cell(colspan:2)[*Turnitin Bilgileri*],
          [Ödev Numarası],g("report_id"),
          [Rapor Tarihi],g("report_date"),
          [Benzerlik Oranı],[Alıntılar hariç: #g("similarity_excl") #linebreak() Alıntılar dahil: #g("similarity_incl")]
        )
        v(8pt)
        cl([SOSYAL BİLİMLER ENSTİTÜSÜ MÜDÜRLÜĞÜNE,],size:10pt,bold:true)
        v(8pt)
        [Yukarıda bilgileri bulunan öğrenciye ait tez çalışmasının a) Kapak sayfası, b) Giriş, c) Ana Bölümler ve d) Sonuç kısımlarından oluşan toplam #g("report_pages") sayfalık kısmına ilişkin olarak Turnitin adlı intihal tespit programından ilgili Enstitü Tez Çalışması Benzerlik Raporu Alınması ve Kullanılması Uygulama Esaslarında belirlenen filtrelemeler uygulanarak yukarıdaki detayları verilen ve ekte sunulan rapor alınmıştır.]
        v(10pt)
        if not fresh{
          block([Danışman tarafından uygun olan seçenek işaretlenmelidir:])
          block([#if g("report_decision")=="within"{[☑]}else{[☐]} Benzerlik oranları belirlenen limitleri aşmıyor ise:])
          block([#if g("report_decision")=="reason"{[☑]}else{[☐]} Benzerlik oranları belirlenen limitleri aşıyor, ancak danışmanı intihal yapılmadığı kanısında ise:])
          [Gerekçe: #if has("report-reason"){s("report-reason")}]
          parbreak()
        }
        [Yukarıda yer alan beyanın ve ekte sunulan Tez Çalışması Benzerlik Raporunun doğruluğunu onaylarım.]
        parbreak()
        [Benzerlik taraması yukarıda verilen ölçütlere uygun olarak tarafımca yapılmıştır. İlgili tezin benzerlik raporunun uygun olduğunu beyan ederim.]
        v(20pt)
        align(right,block(width:60mm,align(center,[Danışman Öğretim Üyesi #linebreak() #g("advisor") #linebreak() #if print{[(İmza)]}])))
      }
    }
    notice(fresh and has("report-reason"),[Gerekçe alanı eski benzerlik raporu biçimine aittir. Eski kılavuz sürümünü seçin ya da ilgili açıklamayı yeni rapora ekleyin.])
    if fresh and has("acknowledgements"){next();cl([TEŞEKKÜR],bold:true);v(24pt);s("acknowledgements")}
    next()
  }
  set heading(numbering:none)
  show heading:h=>block(width:100%,above:0pt,below:if fresh{24pt+lead}else{36pt+lead},sticky:true,cl(h.body,bold:true))
  let front(t,outlined:true)={next();heading(level:1,outlined:outlined,t)}
  counter(page).update(1)
  let folio(format)=context{
    let p=here().page()
    let blank=query(metadata.where(value:"akdeniz-blank")).any(m=>m.location().page()==p)
    let cv=query(metadata.where(value:"akdeniz-cv")).any(m=>m.location().page()==p)
    if not cv and (not blank or query(heading.where(level:1)).any(h=>h.location().page()==p)){counter(page).display(format)}
  }
  set page(numbering:"i",header:if fresh{none}else{context align(right,folio("i"))},header-ascent:8.5mm,footer:if fresh{context align(center,folio("i"))}else{none},footer-descent:7mm)
  let abs(en:false)={
    front(if en{if fresh{[ABSTRACT]}else{[SUMMARY]}}else{[ÖZET]})
    if fresh or en{
      cl(if en{upper(g("title_en",d:meta.title))}else{up(meta.title)},bold:true)
      v(12pt)
    }
    s(if en{"abstract-en"}else{"abstract"})
    let keys=if en{meta.keywords_en_list}else{meta.keywords_list}
    if keys!=(){
      set par(first-line-indent:0pt)
      [#strong(if en{if fresh{[Keywords:]}else{[Key Words:]}}else{[Anahtar Kelimeler:]}) #keys.join(if fresh{", "}else{"; "})]
    }
  }
  if fresh{if has("abstract"){abs()};if has("abstract-en"){abs(en:true)}}
  notice(named and not fresh and has("funding") ,[Destek bilgisi eski kapak sürümünde yer almaz. Yeni kılavuz sürümünü ya da eski tezde uygun teşekkür bölümünü kullanın.])
  front(if fresh{[İÇİNDEKİLER]}else{[İ Ç İ N D E K İ L E R]},outlined:fresh)
  {
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:if fresh{lead+6pt}else{lead})
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:if fresh{lead}else{4pt},inset:(left:(e.level - 1)*4mm),{
      if ordinal and e.element.numbering=="1.1." and e.level==1 and not (is-intro(e.element.body) or is-conclusion(e.element.body)){
        cl([#ord(counter(heading).at(e.element.location()).first()) BÖLÜM],bold:true)
        grid(columns:(1fr,auto),column-gutter:6pt,align:left+top,cl(upc(e.body()),bold:true),e.page())
      }else{
        let prefix=if ordinal and (e.level==1 and (is-intro(e.element.body) or is-conclusion(e.element.body)) or e.element.numbering=="1.1." and counter(heading).at(e.element.location()).first()==0){[]}else{e.prefix()}
        [#prefix #if e.element.numbering=="1.1."{if e.level==1{upc(e.body())}else{titlecase(e.body())}}else{e.body()} #if not(fresh and plain(e.element.body)=="ÖZGEÇMİŞ"){[#box(width:1fr,repeat[.]) #e.page()]}]
      }
    }))
    outline(title:none,depth:if fresh{3}else{4})
  }
  let lists(t,k)=context if query(figure.where(kind:k,outlined:true)).len()>0{
    front(t)
    set par(first-line-indent:0pt,leading:lead,spacing:if fresh{lead+6pt}else{lead},justify:false)
    outline(title:none,target:figure.where(kind:k,outlined:true),indent:auto)
  }
  if fresh{lists([TABLOLAR DİZİNİ],table);lists([ŞEKİLLER DİZİNİ],image)}else{lists([ŞEKİLLER LİSTESİ],image);lists([TABLOLAR LİSTESİ],table)}
  if has("abbreviations") or has("symbols"){
    front(if fresh{[SİMGELER VE KISALTMALAR]}else{[KISALTMALAR LİSTESİ]})
    set par(first-line-indent:0pt)
    if has("abbreviations"){block(s("abbreviations"))}
    if has("symbols"){block(s("symbols"))}
  }
  if not fresh{
    if has("abstract"){abs()}
    if has("abstract-en"){abs(en:true)}
    if named and has("acknowledgements"){front([TEŞEKKÜR]);s("acknowledgements")}
  }
  next()
  if double{metadata("akdeniz-blank");pagebreak(to:"odd",weak:true)}
  counter(page).update(1)
  set page(margin:if double{(inside:40mm,outside:25mm,top:25mm,bottom:25mm)}else{margins},numbering:"1",header:if fresh{none}else{context if counter(page).get().first()>1{align(right,folio("1"))}},footer:if fresh{context align(center,folio("1"))}else{none})
  counter(heading).update(0)
  let chapterbreak()={next();if double{metadata("akdeniz-blank");pagebreak(to:"odd",weak:true)}}
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:if fresh{6pt}else{4pt})
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,above:if fresh{6pt}else{0pt},below:if fresh{12pt}else{0pt},{
    set text(size:if fresh{12pt}else{10pt})
    set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
    align(left,if fresh{[#strong[#c.supplement #c.counter.display(c.numbering).] #c.body]}else{[#c.supplement #c.counter.display(c.numbering) #c.body]})
  })
  show table.cell:set text(size:if fresh{12pt}else{10pt})
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  set table(align:left+top)
  show figure:set block(above:lead,below:lead)
  let appmode=state("akdeniz-appendix",false)
  show figure.where(kind:table):f=>context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header or not oni-exceeds-page(t,share:.9){f}else{
      let n=t.columns.len()
      let tw=if fresh{145mm}else{160mm}
      let w=if t.columns.all(x=>x==auto){tw}else{measure(t,width:tw).width}
      set table(stroke:(_,y)=>if y==0{(bottom:.5pt)})
      show table.cell:c=>context {
        let cont=c.y==0 and here().page()>f.location().page()
        let cap=if cont{
          block(width:w,above:0pt,below:0pt,{
            set text(size:if fresh{12pt}else{10pt})
            set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
            let ch=if appmode.at(f.location()){[Ek #counter(heading).at(f.location()).first()]}else{counter(heading).at(f.location()).first()}
            let x=f.caption.counter.at(f.location()).first()
            align(left,if fresh{[#strong[Tablo #ch.#x (devam).] #f.caption.body]}else{[Tablo #ch.#x (devam) #f.caption.body]})
          })
        }else{[]}
        let gap=if cont{measure(cap,width:w).height+6pt}else{0pt}
        block(width:if t.columns.all(x=>x==auto){w*c.colspan/n}else{auto},above:0pt,below:0pt,{
          if c.y==0 and c.x==0{if cont{place(top+left,pdf.artifact(cap))};place(top+left,dy:gap,line(length:w,stroke:.7pt))}
          if cont{v(gap,weak:false)}
          c
        })
      }
      f
    }
  }
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Denklem])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show quote.where(block:true):q=>block(inset:(left:12.5mm),{set text(size:if fresh{12pt}else{10pt});set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt);q.body})
  {
    set heading(numbering:"1.1.")
    show heading:h=>{
      if h.level==1{
        chapterbreak()
        if ordinal and is-intro(h.body){counter(heading).update(0)}
        for target in (figure.where(kind:image),figure.where(kind:table),math.equation) {counter(target).update(0)}
        let n=counter(heading).at(h.location()).first()
        block(width:100%,above:0pt,below:if fresh{24pt+lead}else{36pt+lead},sticky:true,{
          if ordinal{
            if is-intro(h.body) or is-conclusion(h.body){cl(upc(h.body),bold:true)}else{cl([#ord(n) BÖLÜM],bold:true);v(lead);cl(upc(h.body),bold:true)}
          }else{cl([#n. #upc(h.body)],bold:true)}
        })
      }else{
        block(width:100%,above:if fresh{12pt+lead}else{18pt+lead},below:if fresh{6pt+lead}else{lead},sticky:true,{
          set par(first-line-indent:0pt)
          align(left,strong([#if not(fresh and h.level>3) and counter(heading).at(h.location()).first()>0{numbering(h.numbering,..counter(heading).at(h.location()))} #titlecase(h.body)]))
        })
      }
    }
    s("body")
  }
  if has("bibliography") or has("bib_manual"){
    front(if fresh{[KAYNAKLAR]}else{[K A Y N A K Ç A]})
    if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:12.5mm)}else{s("bib_manual")}
  }
  if has("appendix"){
    if fresh{front([EKLER])}else{next()}
    counter(heading).update(0)
    appmode.update(true)
    set heading(numbering:"EK 1.")
    set figure(numbering:n=>[Ek #counter(heading).get().first().#n])
    set math.equation(numbering:n=>[(Ek #counter(heading).get().first().#n)])
    show heading.where(level:1):h=>{
      let n=counter(heading).at(h.location()).first()
      if n>1{chapterbreak()}
      for target in (figure.where(kind:image),figure.where(kind:table),math.equation) {counter(target).update(0)}
      block(width:100%,above:0pt,below:lead,sticky:true,cl([#numbering("EK 1.",n) #upc(h.body)],bold:true))
    }
    show heading.where(level:2):set heading(numbering:none,outlined:false)
    let a=s("appendix")
    let elements=if a.has("children"){a.children}else{(a,)}
    if not elements.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1)[Ek]}
    a
  }
  if named and has("cv"){
    next()
    if fresh{metadata("akdeniz-cv")}
    {set heading(numbering:none);heading(level:1)[ÖZGEÇMİŞ]}
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    set table(stroke:.5pt,inset:4pt,align:left+top)
    if fresh{
      for (title, cells) in (
        ([Kişisel Bilgiler],([Adı Soyadı],names,[ORCID],g("orcid"))),
        ([Eğitim Bilgileri],([Eğitim],g("cv_education"))),
        ([İş Deneyimi],([Deneyim],g("cv_experience"))),
        ([Yabancı Dil(ler)],([Dil],g("cv_languages"))),
        ([Proje Deneyimi],([Proje],g("cv_projects"))),
      ){
        strong(title)
        block(below:8pt,table(columns:(40mm,1fr),..cells))
      }
      block([*Yayınlar ve Bildiriler*])
      s("cv")
    }else{
      table(columns:(40mm,1fr),[Adı ve SOYADI],names,table.cell(colspan:2,align:center)[*EĞİTİM DURUMU*],[Eğitim],g("cv_education"),[Yabancı Dil / Diller],g("cv_languages"),table.cell(colspan:2,align:center)[*İŞ DENEYİMİ*],[Deneyim],g("cv_experience"),[Projeler],g("cv_projects"),table.cell(colspan:2,align:center)[*YAYINLAR*],table.cell(colspan:2,s("cv")))
    }
  }
}