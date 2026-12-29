#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=str(meta.at(k,default:d))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let who=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let degree=g("degree_type",d:"master")
  let deg=if degree=="doctor"{"Doktora Tezi"}else if degree=="arts"{"Sanatta Yeterlik Tezi"}else{"Yüksek Lisans Tezi"}
  let up(x)=upper(x.replace("i","İ").replace("ı","I"))
  let upc(c)=if c.has("text"){up(c.text)}else if c.has("children"){c.children.map(upc).join()}else{upper(c)}
  let titlecase(c)=if c.has("text"){
    c.text.split(" ").enumerate().map(((i,w))=>if w==""{w}else if i>0 and lower(w) in ("ve","veya","ile","ya","da","de","için","gibi"){lower(w)}else{up(w.clusters().first())+w.clusters().slice(1).join()}).join(" ")
  }else if c.has("children"){c.children.map(titlecase).join()}else{c}
  let next()=pagebreak(weak:true)
  let cl(c,bold:false)=block(width:100%,above:0pt,below:0pt,align(center,par(justify: false, first-line-indent: 0pt, text(weight:if bold{"bold"}else{"regular"},c))))
  let lead=8.7pt
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:12pt,lang:"tr",region:"TR",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:35mm,right:25mm,top:30mm,bottom:25mm),numbering:none)
  set par(first-line-indent:0pt,justify:true,leading:lead,spacing:lead+6pt)
  // The publisher supplies the blue/red outer binding. This is the inner printed leaf.
  {
    set par(leading:7pt,spacing:7pt,justify:false)
    place(top+center,dy:404pt,block(width:100%,{
      cl(up(meta.title),bold:true)
      v(9pt)
      cl(deg)
      v(9pt)
      if named{cl(who)}
      v(9pt)
      cl([Eskişehir #g("year")])
    }))
    v(1pt,weak:false)
  }
  next()
  counter(page).update(1)
  set page(numbering:"i",footer:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:h=>block(width:100%,sticky:true,above:0pt,below:lead+6pt,cl(h.body,bold:true))
  {
    // Semantic invisible outline anchor for the title sheet.
    show heading:h=>v(0pt)
    heading(level:1)[BAŞLIK SAYFASI]
  }
  {
    set par(justify:false,leading:lead,spacing:lead+6pt)
    place(top+center,dy:43pt,cl(up(meta.title),bold:true))
    place(top+center,dy:184pt,cl(who))
    place(top+center,dy:287pt,block(width:100%,{
      cl(up(deg),bold:true)
      v(14.7pt)
      cl(g("department"))
      v(14.7pt)
      cl(g("program"))
      if named and g("advisor")!=""{v(14.7pt);cl([Danışman: #g("advisor")])}
      if named and g("coadvisor")!=""{v(14.7pt);cl([İkinci Danışman: #g("coadvisor")])}
    }))
    place(top+center,dy:459pt,block(width:100%,{
      cl([Anadolu Üniversitesi])
      v(14.7pt)
      cl([Lisansüstü Eğitim Enstitüsü])
      v(14.7pt)
      cl(g("date_month"))
      v(14.7pt)
      cl([Eskişehir])
    }))
    if named and has("funding"){
      place(top+left,dy:600pt,block(width:100%,emph(s("funding"))))
    }
    v(1pt,weak:false)
  }
  next()
  if named{
    heading(level:1)[JÜRİ VE ENSTİTÜ ONAYI]
    if has("approval"){s("approval")}else{
      v(36pt)
      [#if who not in (none,"",[],[ ]){[#who’nın ]}“#meta.title” başlıklı tezi #if g("defense_date")!=""{[#g("defense_date") tarihinde ]}aşağıdaki jüri tarafından değerlendirilerek Anadolu Üniversitesi Lisansüstü Eğitim-Öğretim ve Sınav Yönetmeliği’nin ilgili maddeleri uyarınca,#if g("department")!=""{[ #g("department"),]}#if g("program")!=""{[ #g("program") programında]} #deg olarak kabul edilmiştir.]
      v(34pt)
      let members=g("committee").split("\n").filter(x=>x!="")
      let cells=range(if degree=="master"{3}else{5}).map(i=>{
        let el=members.at(i,default:"").split("|")
        (if i==0{[Üye (Danışman):]}else{[Üye:]},[#el.first(default:"") #if el.len()>1{linebreak();el.at(1)}],if g("version",d:"digital")=="print"{line(length:100%,stroke:.5pt)}else{[]})
      }).flatten()
      grid(columns:(34mm,1fr,36mm),column-gutter:8pt,row-gutter:21pt,align:left+top,[],strong[Ünvanı Adı Soyadı],strong[İmza],..cells)
      v(32pt)
      align(right,block(width:64mm,align(center,{g("director");v(10pt);[Lisansüstü Eğitim Enstitüsü Müdürü]})))
    }
    next()
  }
  let front(title)={next();heading(level:1,title)}
  set page(numbering:"i",footer:context align(center,text(size:11pt,counter(page).display("i"))),footer-descent:5mm)
  let abstract(en:false)={
    front(if en{[ABSTRACT]}else{[ÖZET]})
    v(26pt)
    cl(if en{upper(g("title_en",d:meta.title))}else{up(meta.title)},bold:true)
    v(26pt)
    if named{cl(who);v(14.7pt)}
    cl(if en{g("department_en",d:g("department"))}else{g("department")})
    v(14.7pt)
    cl(if en{g("program_en",d:g("program"))}else{g("program")})
    v(14.7pt)
    cl(if en{[Graduate School of Anadolu University, #g("date_en",d:g("date_month"))]}else{[Anadolu Üniversitesi, Lisansüstü Eğitim Enstitüsü, #g("date_month")]})
    if named and g("advisor")!=""{v(14.7pt);cl(if en{[Supervisor: #g("advisor_en",d:g("advisor"))]}else{[Danışman: #g("advisor")]})}
    if named and g("coadvisor")!=""{v(14.7pt);cl(if en{[Co-supervisor: #g("coadvisor_en",d:g("coadvisor"))]}else{[İkinci Danışman: #g("coadvisor")]})}
    v(14.7pt)
    s(if en{"abstract-en"}else{"abstract"})
    let keys=if en{meta.keywords_en_list}else{meta.keywords_list}
    if keys!=(){block([#strong(if en{[Keywords:]}else{[Anahtar Sözcükler:]}) #keys.join(", ")])}
  }
  if has("abstract"){abstract()}
  if has("abstract-en"){abstract(en:true)}
  if named and has("acknowledgements"){front(up(g("ack_kind",d:"TEŞEKKÜR")));s("acknowledgements")}
  if named{
    front([ETİK İLKE VE KURALLARA UYGUNLUK BEYANNAMESİ])
    align(right,g("declaration_date"))
    if has("declaration"){s("declaration")}else{
      [Bu tezin bana ait özgün bir çalışma olduğunu; araştırmanın bütün aşamalarında bilimsel etik ilke ve kurallara uygun davrandığımı ve kullanılan kaynakları gösterdiğimi beyan ederim.]
      v(20pt)
      [Beyanımın aksinin tespit edilmesi hâlinde doğabilecek ahlaki ve hukuki sorumluluğu kabul ederim.]
    }
    v(42pt)
    align(right,block(width:50mm,align(center,{if g("version",d:"digital")=="print"{line(length:80%,stroke:.5pt);v(8pt);[İmza];v(8pt)};who})))
    front([ÜRETKEN YAPAY ZEKÂ KULLANIM BEYANI])
    align(right,g("declaration_date"))
    if has("ai-declaration"){s("ai-declaration")}else if g("ai_use",d:"undecided")=="yes"{
      [Bu tezi hazırlarken #g("ai_tools") üretken yapay zekâ programlarından #g("ai_purpose") amacıyla destek aldığımı ve elde ettiğim bilgilerin doğruluğunu kontrol ettiğimi beyan ederim.]
    }else if g("ai_use",d:"undecided")=="no"{
      [Bu tezi hazırlarken üretken yapay zekâ programlarından destek almadığımı beyan ederim.]
    }else{[Üretken yapay zekâ kullanımı ve kullanım amacı:]}
    v(42pt)
    align(right,block(width:50mm,align(center,{if g("version",d:"digital")=="print"{line(length:80%,stroke:.5pt);v(8pt);[İmza];v(8pt)};who})))
  }
  next()
  front([İÇİNDEKİLER])
  align(right,strong[Sayfa])
  {
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:6pt,inset:(left:(e.level - 1)*4mm),{
      set text(weight:"bold",style:"normal")
      [#e.prefix() #if e.element.numbering!=none and e.level==1{upc(e.body())}else if e.element.numbering!=none and e.level==2{titlecase(e.body())}else{e.body()} #if e.element.body.fields().at("text",default:"") not in ("EKLER","ÖZ GEÇMİŞ"){box(width:1fr,repeat[.]);e.page()}]
    }))
    outline(title:none,indent:auto,depth:5)
  }
  let graphic=if g("graphic_type",d:"figure")=="visual"{[Görsel]}else{[Şekil]}
  let listing(t,k)=context if query(figure.where(kind:k,outlined:true)).len()>0{
    front(t)
    align(right,strong[Sayfa])
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:12pt,[#e.prefix() #e.body() #box(width:1fr,repeat[.]) #e.page()]))
    outline(title:none,target:figure.where(kind:k,outlined:true),indent:auto)
  }
  listing([TABLOLAR DİZİNİ],table)
  listing(if g("graphic_type",d:"figure")=="visual"{[GÖRSELLER DİZİNİ]}else{[ŞEKİLLER DİZİNİ]},image)
  if has("symbols") or has("abbreviations"){
    front(if has("symbols") and has("abbreviations"){[SİMGELER VE KISALTMALAR DİZİNİ]}else if has("symbols"){[SİMGELER DİZİNİ]}else{[KISALTMALAR DİZİNİ]})
    set par(leading:lead,spacing:lead+12pt)
    if has("symbols"){block(s("symbols"))}
    if has("abbreviations"){block(s("abbreviations"))}
  }
  next()
  set page(numbering:"1",footer:context {
    let p=here().page()
    let marker=query(metadata.where(value:"anadolu-blank")).any(m=>m.location().page()==p)
    if not marker or query(heading.where(level:1)).any(h=>h.location().page()==p){align(center,text(size:11pt,counter(page).display("1")))}
  })
  if g("print_mode",d:"single")=="double"{metadata("anadolu-blank");pagebreak(to:"odd",weak:true)}
  counter(page).update(1)
  counter(heading).update(0)
  let chap=state("anadolu-chapter","")
  let num(n)={let x=chap.get();if x==""{str(n)}else{[#x.#n]}}
  let reset(x)={
    chap.update(x)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let chapterbreak()={next();if g("print_mode",d:"single")=="double"{metadata("anadolu-blank");pagebreak(to:"odd",weak:true)}}
  set figure(numbering:num,gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:image):set figure(supplement:graphic)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,above:0pt,below:0pt,{
    set text(size:10pt)
    set par(justify:false,leading:1.5pt,spacing:1.5pt)
    align(left,{strong([#c.supplement #c.counter.display(c.numbering)]);v(6pt);emph(titlecase(c.body))})
  })
  show figure:set block(above:20.7pt,below:6pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  set table(align:left+top)
  show figure.where(kind:table):f=>context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header or not oni-exceeds-page(t,share:0.85){f}else{
      let n=t.columns.len()
      let w=if t.columns.all(x=>x==auto){150mm}else{measure(t,width:150mm).width}
      set table(stroke:(_,y)=>if y==0{(bottom:.5pt)})
      show table.cell:c=>context {
        let cont=c.y==0 and here().page()>f.location().page()
        let cap=if cont{
          block(width:w,above:0pt,below:0pt,{
            set text(size:10pt)
            set par(justify:false,leading:1.5pt,spacing:1.5pt)
            strong([Tablo #chap.at(f.location()).#f.caption.counter.at(f.location()).first() (Devam)])
            v(6pt)
            emph(titlecase(f.caption.body))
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
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set math.equation(numbering:n=>[(#num(n))],supplement:[Denklem])
  show math.equation:set block(above:6pt,below:6pt)
  show quote.where(block:true):q=>block(inset:(left:20mm),text(size:10pt,q.body))
  {
    set heading(numbering:"1.1")
    show heading:h=>{
      if h.level==1{chapterbreak();reset(str(counter(heading).at(h.location()).first()))}
      let hnum=if h.level<=5{numbering(h.numbering,..counter(heading).at(h.location()))}else{[]}
      let label=if h.level==1{upc(h.body)}else if h.level==2{titlecase(h.body)}else{h.body}
      block(width:100%,above:lead+6pt,below:lead+6pt,sticky:true,align(left,text(weight:if h.level<=4{"bold"}else{"regular"},style:if h.level>=4{"italic"}else{"normal"},[#hnum #label])))
    }
    s("body")
  }
  if has("bibliography") or has("bib_manual"){
    next()
    front([KAYNAKÇA])
    if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:7.8pt,hanging-indent:12.5mm)}else{s("bib_manual")}
  }
  if has("appendix"){
    next()
    set page(numbering:none,footer:none)
    front([EKLER])
    counter(heading).update(0)
    set heading(numbering:"EK-1.",outlined:false)
    set figure(outlined:false)
    show heading.where(level:1):h=>{
      let n=counter(heading).at(h.location()).first()
      if n>1{next()}
      reset("EK-"+str(n))
      block(width:100%,sticky:true,above:lead+6pt,below:lead+6pt,align(left,text(weight:"regular",[#numbering("EK-1.",n) #titlecase(h.body)])))
    }
    show heading.where(level:2):set heading(numbering:none,outlined:false)
    show heading.where(level:3):set heading(numbering:none,outlined:false)
    let a=s("appendix")
    let parts=if a.has("children"){a.children}else{(a,)}
    if not parts.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1)[Ek]}
    a
  }
  if named and g("version",d:"digital")!="print" and has("biography"){
    block(width:100%,above:6pt,below:6pt,[Kişisel öz geçmiş yalnızca enstitüye teslim edilen basılı nüshada yer alır. Ulusal Tez Merkezi için kişisel bilgi içermeyen öz geçmiş bölümünü kullanın.])
  }
  if named and ((g("version",d:"digital")=="print" and has("biography")) or has("cv-public")){
    next()
    set page(numbering:none,footer:none)
    front([ÖZ GEÇMİŞ])
    if g("version",d:"digital")=="print" and has("biography"){s("biography")}else{s("cv-public")}
  }
}
