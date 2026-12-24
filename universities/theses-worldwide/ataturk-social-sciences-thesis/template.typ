#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let g(k,d:"")=str(meta.at(k,default:d))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let phd=g("degree_type",d:"master")=="doctor"
  let degree=if phd{"Doktora Tezi"}else{"Yüksek Lisans Tezi"}
  let degree-en=if phd{"DOCTORAL DISSERTATION"}else{"MASTER’S THESIS"}
  let isnad=g("reference_mode",d:"apa")=="isnad"
  let print=g("version",d:"electronic")=="paper"
  let up(x)=upper(x.replace("i","İ").replace("ı","I"))
  let upc(c)=if c.has("text"){up(c.text)}else if c.has("children"){c.children.map(upc).join()}else{upper(c)}
  let titlecase(c)=if c.has("text"){c.text.split(" ").map(w=>if w==""{w}else if lower(w) in ("ve","veya","ile","ya","da","de","için","gibi"){lower(w)}else{up(w.clusters().first())+w.clusters().slice(1).join()}).join(" ")}else if c.has("children"){c.children.map(titlecase).join()}else{c}
  let plain(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join()}else{""}
  let unnumbered(c)=up(plain(c)) in ("GİRİŞ","SONUÇ","SONUÇLAR","SONUÇ VE ÖNERİLER","INTRODUCTION","INTRODUCTİON","CONCLUSION","CONCLUSİON")
  let ord(n)=("BİRİNCİ","İKİNCİ","ÜÇÜNCÜ","DÖRDÜNCÜ","BEŞİNCİ","ALTINCI","YEDİNCİ","SEKİZİNCİ","DOKUZUNCU","ONUNCU").at(n - 1,default:str(n)+".")
  let next()=pagebreak(weak:true)
  let lead=8.7pt
  let cl(c,bold:false)=block(width:100%,above:0pt,below:0pt,{set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt);align(center,text(weight:if bold{"bold"}else{"regular"},c))})
  set text(font:latin-serif,size:12pt,lang:"tr",region:"TR",fill:black,top-edge:1em,bottom-edge:0pt)
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:(top:190mm,bottom:40mm,left:55mm,right:55mm),numbering:none)
  set par(leading:1.8pt,spacing:7.8pt,first-line-indent:0pt)
  cl(up(meta.title),bold:true)
  v(6pt)
  cl(names,bold:true)
  v(6pt)
  cl(degree,bold:true)
  v(6pt)
  cl(g("department"),bold:true)
  v(6pt)
  cl(g("year"),bold:true)
  v(6pt)
  cl([(Her hakkı saklıdır.)])
  next()
  set page(margin:(left:30mm,right:20mm,top:20mm,bottom:20mm))
  cl([T.C.])
  cl([ATATÜRK ÜNİVERSİTESİ])
  cl([SOSYAL BİLİMLER ENSTİTÜSÜ])
  cl(up(g("department")))
  cl(up(g("discipline")))
  v(84pt)
  cl(up(meta.title),bold:true)
  v(6pt)
  if g("title_en")!=""{cl([( #g("title_en") )])}
  v(84pt)
  cl(up(degree))
  v(84pt)
  cl(names)
  v(84pt)
  if named{cl([Danışman: #g("advisor")]);if g("coadvisor")!=""{cl([İkinci Danışman: #g("coadvisor")])}}
  v(1fr)
  cl([Erzurum-#g("year")])
  v(55pt)
  next()
  counter(page).update(1)
  set page(numbering:"i",footer:none)
  set par(justify:true,leading:lead,spacing:lead+6pt,first-line-indent:(amount:12.5mm,all:true))
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:h=>block(width:100%,above:0pt,below:24pt,sticky:true,cl(h.body,bold:true))
  let front(t)={
    next()
    v(42pt)
    heading(level:1,t)
  }
  if named{
    front([KABUL VE ONAY TUTANAĞI])
    if has("approval"){s("approval")}else{
      [#g("advisor") danışmanlığında, #names tarafından hazırlanan bu çalışma, #g("defense_date") tarihinde aşağıdaki jüri tarafından #g("department") #g("discipline") Bilim Dalı’nda #degree olarak #g("approval_vote") ile kabul edilmiştir.]
      v(18pt)
      let members=g("committee").split("\n").filter(x=>x!="")
      let cells=range(if phd{5}else{3}).map(i=>{
        let f=members.at(i,default:"").split("|")
        let label=if i==0{[Jüri Başkanı:]}else if i==1{[Danışman:]}else{[Jüri Üyesi:]}
        (label,stack(dir:ttb,spacing:2pt,..f),if print{line(length:30mm,stroke:.5pt)}else{[]})
      }).flatten()
      {
        set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
        grid(columns:(35mm,1fr,35mm),column-gutter:5pt,row-gutter:9pt,align:left+top,..cells)
        if g("coadvisor")!=""{
          v(12pt)
          grid(columns:(35mm,1fr,38mm),column-gutter:5pt,align:left+top,[İkinci Tez Danışmanı:],g("coadvisor"),g("coadvisor_decision"))
        }
      }
      v(14pt)
      [Bu tezin Atatürk Üniversitesi Lisansüstü Eğitim ve Öğretim Yönetmeliği’nin ilgili maddelerinde belirtilen şartları yerine getirdiğini onaylarım.]
      align(right,block(width:60mm,{set par(first-line-indent:0pt);g("defense_date");v(18pt);g("director");linebreak();[Enstitü Müdürü]}))
      if has("funding"){set par(first-line-indent:0pt);s("funding")}
    }
    next()
  }else{counter(page).update(2)}
  set page(footer:context align(center,counter(page).display("i")),footer-descent:0mm)
  if named{
    front([ETİK BİLDİRİM SAYFASI])
    if has("ethics"){s("ethics")}else{
      [#degree olarak sunduğum “#meta.title” başlıklı çalışmanın tarafımdan bilimsel etik ilkelere uyularak yazıldığını ve yararlandığım eserleri kaynakçada gösterdiğimi beyan ederim.]
      v(24pt)
      align(right,block(width:60mm,{set par(first-line-indent:0pt);g("declaration_date");v(24pt);if print{line(length:35mm,stroke:.5pt);v(12pt)};names}))
      if g("embargo")!=""{v(48pt);g("embargo")}
    }
    if has("acknowledgements"){front([ÖNSÖZ]);s("acknowledgements");parbreak();names}
  }
  let abs(en:false)={
    front(if en{[ABSTRACT]}else{[ÖZET]})
    set par(justify:true,first-line-indent:0pt,leading:1.8pt,spacing:7.8pt)
    cl(if en{degree-en}else{up(degree)},bold:true)
    v(6pt)
    cl(if en{upper(g("title_en",d:meta.title))}else{up(meta.title)},bold:true)
    v(6pt)
    cl(names,bold:true)
    v(6pt)
    context cl([Erzurum #g("year"), #counter(page).final().first() #if en{[Pages]}else{[Sayfa]}],bold:true)
    v(20pt)
    s(if en{"abstract-en"}else{"abstract"})
    let keys=if en{meta.keywords_en_list}else{meta.keywords_list}
    if keys!=(){v(6pt);[#strong(if en{[Keywords:]}else{[Anahtar Kelimeler:]}) #keys.join(", ")]}
  }
  if has("abstract"){abs()}
  if has("abstract-en"){abs(en:true)}
  front([İÇİNDEKİLER])
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:lead,inset:(left:(e.level - 1)*6mm),{
      if e.level==1 and e.element.numbering=="1.1." and not unnumbered(e.element.body){
        [#ord(counter(heading).at(e.element.location()).first()) BÖLÜM #box(width:1fr,repeat[.]) #e.page()]
        linebreak()
        [#e.prefix() #upc(e.body()) #box(width:1fr,repeat[.]) #e.page()]
      }else{
        let p=if e.element.numbering=="1.1." and (unnumbered(e.element.body) or counter(heading).at(e.element.location()).first()==0){[]}else{e.prefix()}
        [#p #if e.element.numbering=="1.1." and e.level>1{titlecase(e.body())}else{e.body()} #box(width:1fr,repeat[.]) #e.page()]
      }
    }))
    outline(title:none,depth:4)
  }
  let lists(t,k)=context if query(figure.where(kind:k,outlined:true)).len()>0{
    front(t)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    outline(title:none,target:figure.where(kind:k,outlined:true),indent:auto)
  }
  lists([TABLOLAR DİZİNİ],table)
  lists([ŞEKİLLER DİZİNİ],image)
  if has("abbreviations") or has("symbols"){
    front([KISALTMALAR VE SİMGELER DİZİNİ])
    set par(first-line-indent:0pt)
    if has("abbreviations"){block(s("abbreviations"))}
    if has("symbols"){block(s("symbols"))}
  }
  next()
  set page(margin:(left:30mm,right:if g("print_mode",d:"single")=="double"{30mm}else{20mm},top:20mm,bottom:20mm))
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(page).update(1)
  counter(heading).update(0)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure:set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,{
    set par(justify:false,first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    align(left,if isnad{[#strong[#c.supplement #c.counter.display(c.numbering).] #c.body]}else{[#strong[#c.supplement #c.counter.display(c.numbering).] #linebreak() #emph(c.body)]})
  })
  show figure:set block(above:12pt,below:12pt)
  show table.cell:set text(size:if g("table_size",d:"12")=="9"{9pt}else if g("table_size",d:"12")=="10"{10pt}else{12pt})
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  set table(align:left+top)
  show figure.where(kind:table):f=>context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header or not oni-exceeds-page(t,share:.9){f}else{
      let n=t.columns.len()
      let width=if g("print_mode",d:"single")=="double"{150mm}else{160mm}
      let w=if t.columns.all(x=>x==auto){width}else{measure(t,width:width).width}
      set table(stroke:(_,y)=>if y==0{(bottom:.5pt)})
      show table.cell:c=>context {
        let cont=c.y==0 and here().page()>f.location().page()
        let cap=if cont{
          block(width:w,above:0pt,below:0pt,{
            set text(size:12pt)
            set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
            align(left,[#strong[Tablo #f.caption.counter.at(f.location()).first() (Devam)] #if isnad{f.caption.body}else{[#linebreak() #emph(f.caption.body)]}])
          })
        }else{[]}
        let gap=if cont{measure(cap,width:w).height+6pt}else{0pt}
        block(width:if t.columns.all(x=>x==auto){w*c.colspan/n}else{auto},above:0pt,below:0pt,{
          if c.y==0 and c.x==0{if cont{place(top+left,pdf.artifact(cap))};place(top+left,dy:gap,line(length:w,stroke:.9pt))}
          if cont{v(gap,weak:false)}
          c
        })
      }
      f
    }
  }
  set math.equation(numbering:"(1)",supplement:[Denklem])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show quote.where(block:true):q=>block(inset:(left:12.5mm,right:10mm),{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    q.body
  })
  {
    set heading(numbering:"1.1.")
    show heading:h=>{
      if h.level==1{
        next()
        v(42pt)
        if unnumbered(h.body){
          if up(plain(h.body)) in ("GİRİŞ","INTRODUCTION","INTRODUCTİON"){counter(heading).update(0)}
          block(width:100%,above:0pt,below:24pt,sticky:true,cl(upc(h.body),bold:true))
        }else{
          let n=counter(heading).at(h.location()).first()
          block(width:100%,above:0pt,below:24pt,sticky:true,{
            cl([#ord(n) BÖLÜM],bold:true)
            v(24pt)
            cl([#n. #upc(h.body)],bold:true)
          })
        }
      }else{
        block(width:100%,above:12pt,below:12pt,sticky:true,inset:(left:if h.level>=4{12.5mm}else{0pt}),{
          set par(first-line-indent:0pt,leading:if h.level>=4{lead}else{1.8pt})
          align(left,text(weight:"bold",style:if h.level in (3,5){"italic"}else{"normal"},[#if counter(heading).at(h.location()).first()>0{numbering(h.numbering,..counter(heading).at(h.location()))} #titlecase(h.body)]))
        })
      }
    }
    s("body")
  }
  if has("bibliography") or has("bib_manual"){
    front([KAYNAKÇA])
    if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:12.5mm)}else{s("bib_manual")}
  }
  if has("appendix"){
    front([EKLER])
    counter(heading).update(0)
    set heading(numbering:"Ek 1.")
    show heading.where(level:1):h=>{
      let n=counter(heading).at(h.location()).first()
      if n>1{next()}
      block(width:100%,above:lead,below:lead,sticky:true,{set par(first-line-indent:0pt);strong([#numbering("Ek 1.",n) #h.body])})
    }
    show heading.where(level:2):set heading(numbering:none,outlined:false)
    s("appendix")
  }
  if named and has("cv"){front([ÖZ GEÇMİŞ]);s("cv")}
}
