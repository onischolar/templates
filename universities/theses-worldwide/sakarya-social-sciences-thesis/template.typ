#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k,d:"") = str(meta.at(k,default:d))
  let slot(k) = slots.at(k,default:none)
  let has(k) = slot(k) not in (none,[])
  let named = not meta.is_blind
  let name = if named {meta.authors.map(a=>a.name).join(", ")} else {""}
  let doctoral = get("degree_type",d:"master")=="doctor"
  let degree = if doctoral {"Doktora Tezi"} else {"Yüksek Lisans Tezi"}
  let upper-tr(x) = upper(x.replace("i","İ").replace("ı","I"))
  let plain(x) = if x.has("text") {x.text} else if x.has("children") {x.children.map(plain).join()} else {""}
  let display-name(x) = {
    let v=if x==none{("",)}else{str(x).split(" ")}
    if v.len()>1 {v.slice(0,-1).join(" ")+ " "+upper-tr(v.last())} else {v.first()}
  }
  let intro(c) = upper-tr(plain(c)) in ("GİRİŞ","INTRODUCTİON")
  let conclusion(c) = upper-tr(plain(c)) in ("SONUÇ","CONCLUSİON","CONCLUSIONS")
  let next() = pagebreak(weak:true)
  let lead = 8.7pt
  set document(title:meta.title,author:if named {meta.authors.map(a=>a.name)} else {()})
  set text(font:latin-serif,lang:"tr",region:"TR",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:30mm,numbering:none)
  set par(first-line-indent:0pt,justify:true,leading:lead,spacing:lead)
  show link: set text(fill:black)
  let center-line(t,size:14pt,bold:true) = block(width:100%,above:0pt,below:0pt,{
    set par(justify:false,leading:2.1pt,spacing:2.1pt,first-line-indent:0pt)
    align(center,text(size:size,weight:if bold {"bold"} else {"regular"},t))
  })
  let identity(inner:false) = {
    center-line([T.C.])
    center-line([SAKARYA ÜNİVERSİTESİ])
    center-line([SOSYAL BİLİMLER ENSTİTÜSÜ])
    if not inner {center-line(upper-tr(get("department")))}
  }
  v(18pt)
  identity()
  v(104pt)
  center-line(upper-tr(meta.title))
  v(1fr)
  center-line(display-name(name),size:12pt)
  v(1fr)
  center-line(upper-tr(degree))
  v(1fr)
  if named {center-line([Danışman: #display-name(get("advisor"))])}
  v(1fr)
  center-line([#upper-tr(get("month")) - #get("year")])
  v(30pt)
  next()
  v(35pt)
  identity(inner:true)
  v(140pt)
  center-line(upper-tr(meta.title),size:16pt)
  v(1fr)
  center-line(upper-tr(degree))
  v(16pt)
  center-line(display-name(name),size:13pt)
  v(1fr)
  align(center,block(width:100%,{
    set text(size:13pt,weight:"bold")
    set par(justify:false,leading:2pt,spacing:2pt)
    grid(columns:(auto,auto,1fr),column-gutter:3pt,align:left+top,
      [Enstitü Anabilim Dalı],[:],get("department"),
      [Enstitü Bilim Dalı],[:],get("discipline"))
  }))
  v(12pt)
  if named {
    let mode = (face:"yüz yüze",online:"online",hybrid:"hibrit").at(get("defense_mode",d:"face"),default:"")
    let vote = (unanimous:"Oybirliği",majority:"Oyçokluğu").at(get("approval_vote"),default:"")
    align(center,text(size:11pt,[Bu tez #get("defense_date") tarihinde #mode olarak savunulmuş olup aşağıdaki isimleri bulunan jüri üyeleri tarafından #vote ile kabul edilmiştir.]))
    v(6pt)
    let entries=get("committee").split("\n").filter(x=>x!="")
    let rows=if doctoral {5}else{3}
    text(size:11pt,table(columns:(3fr,2fr),align:(left+top,center+horizon),inset:4pt,stroke:.4pt,
      table.header([JÜRİ ÜYESİ],[KANAATİ]),
      ..range(calc.max(rows,entries.len())).map(i=>{
        let x=entries.at(i,default:"").split("|")
        (x.first(),x.at(1,default:""))
      }).flatten()))
  }
  next()
  let major(t,outlined:true) = {
    show heading: set block(above:10pt,below:10pt,sticky:true)
    align(center,heading(level:1,numbering:none,outlined:outlined,text(size:14pt,weight:"bold",t)))
  }
  major([ETİK BEYAN FORMU],outlined:false)
  if named {
    if has("declaration") {slot("declaration")} else {
      [Enstitünüz tarafından Uygulama Esasları çerçevesinde alınan Benzerlik Raporuna göre yukarıda bilgileri verilen tez çalışmasının benzerlik oranının herhangi bir intihal içermediğini; aksinin tespit edileceği muhtemel durumda doğabilecek her türlü hukuki sorumluluğu kabul ettiğimi ve Etik Kurul Onayı gerektiği takdirde onay belgesini aldığımı beyan ederim.]
      [Etik kurul onay belgesine ihtiyaç var mıdır?]
      [Evet #square(size:9pt,stroke:.5pt,fill:if get("ethics")=="yes" {black} else {none})]
      [Hayır #square(size:9pt,stroke:.5pt,fill:if get("ethics")=="no" {black} else {none})]
      [(Etik Kurul izni gerektiren araştırmalar aşağıdaki gibidir:]
      list(
        [Anket, mülakat, odak grup çalışması, gözlem, deney, görüşme teknikleri kullanılarak katılımcılardan veri toplanmasını gerektiren nitel ya da nicel yaklaşımlarla yürütülen her türlü araştırmalar,],
        [İnsan ve hayvanların (materyal/veriler dahil) deneysel ya da diğer bilimsel amaçlarla kullanılması,],
        [İnsanlar üzerinde yapılan klinik araştırmalar,],
        [Hayvanlar üzerinde yapılan araştırmalar,],
        [Kişisel verilerin korunması kanunu gereğince retrospektif çalışmalar.)],
      )
    }
    align(right,block(above:0pt,{set par(leading:1.8pt,spacing:1.8pt);strong(display-name(name));linebreak();strong(get("defense_date"))}))
  }
  if named and (has("preface") or has("acknowledgements")){
    next()
    major([ÖN SÖZ],outlined:false)
    if has("preface"){slot("preface")}else{slot("acknowledgements")}
    align(right,block(above:0pt,{set par(leading:1.8pt,spacing:1.8pt);strong(display-name(name));linebreak();strong(get("defense_date"))}))
  }
  next()
  counter(page).update(1)
  set page(numbering:"i",number-align:center+bottom)
  major([İÇİNDEKİLER],outlined:false)
  set outline(indent:auto)
  show outline.entry: set text(size:12pt)
  show outline.entry: set par(leading:lead,spacing:lead)
  show outline.entry.where(level:1):set text(weight:"bold")
  show outline.entry: e=>if e.element.func()==heading and e.level>1 and e.element.numbering!=none and counter(heading).at(e.element.location()).first()==0 {none}else{link(e.element.location(),block(width:100%,above:0pt,below:lead,inset:(left:(e.level - 1)*4mm),{
    let prefix=if e.element.func()==heading and e.element.numbering!=none {
      if intro(e.element.body) or conclusion(e.element.body) or counter(heading).at(e.element.location()).first()==0 {[]}
      else if e.level==1 {[#counter(heading).at(e.element.location()).first(). BÖLÜM: ]}
      else {[#e.prefix() ]}
    } else if e.element.func()==figure {[#e.prefix(): ]} else {[]}
    [#prefix #if e.element.func()==heading and e.level==1 and e.element.numbering!=none{upper-tr(plain(e.body()))} else {e.body()} #box(width:1fr,repeat[.]) #e.page()]
  }))}
  outline(title:none,depth:4)
  if has("abbreviations") {
    next()
    major([KISALTMALAR])
    slot("abbreviations")
  }
  context {
    if query(figure.where(kind:table)).len()>0 {next();major([TABLO LİSTESİ]);outline(title:none,target:figure.where(kind:table))}
    if query(figure.where(kind:image)).len()>0 {next();major([ŞEKİL LİSTESİ]);outline(title:none,target:figure.where(kind:image))}
  }
  let abstract(en:false) = {
    let a=slot(if en {"abstract-en"}else{"abstract"})
    let kw=if en {meta.keywords_en_list.join(", ")}else{meta.keywords_list.join(", ")}
    let label=if en {([ABSTRACT],[Title of Thesis],[Author of Thesis],[Supervisor],[Accepted Date],[Number of Pages],[Keywords])}else{([ÖZET],[Başlık],[Yazar],[Danışman],[Kabul Tarihi],[Sayfa Sayısı],[Anahtar Kelimeler])}
    // Minimum height reproduces the official abstract table; content extends naturally.
    let content = block(width:100%,inset:4pt,above:0pt,below:0pt,{
      set text(size:10pt,lang:if en {"en"}else{"tr"})
      set par(leading:1.8pt,spacing:1.8pt,justify:true)
      if a!=none {a}
    })
    table(columns:(1fr,1fr),inset:3pt,stroke:.4pt,align:left+top,
      table.cell(colspan:2,align:center,{show heading: h=>text(size:12pt,weight:"bold",h.body);heading(level:1,numbering:none,label.at(0))}),
      table.cell(colspan:2,[#strong(label.at(1)): #if en {get("title_en")}else{meta.title}]),
      table.cell(colspan:2,[#strong(label.at(2)): #display-name(name)]),
      table.cell(colspan:2,[#strong(label.at(3)): #if named{display-name(get("advisor"))}]),
      [#strong(label.at(4)): #get("defense_date")],[#strong(label.at(5)): #get("page_count")],
      table.cell(colspan:2,inset:0pt,context {let h=measure(content,width:150mm).height;block(width:100%,height:if h>(if en{477pt}else{490pt}){auto}else{if en{477pt}else{490pt}},breakable:true,content)}),
      table.cell(colspan:2,[#strong(label.at(6)): #text(size:10pt,kw)])
    )
  }
  next()
  abstract()
  if has("abstract-en") or get("title_en")!="" {
    next()
    abstract(en:true)
  }
  next()
  counter(page).update(1)
  set page(numbering:"1",number-align:center+bottom)
  set heading(numbering:"1.1.")
  show heading: set text(weight:"bold",size:12pt)
  show heading: set par(first-line-indent:0pt,justify:false,leading:lead)
  show heading: set block(above:18.7pt,below:18.7pt,sticky:true)
  show heading.where(level:1): h=> {
    next()
    let n=counter(heading).at(h.location()).first()
    if intro(h.body){counter(heading).update(0)}
    if intro(h.body) or conclusion(h.body) {
      center-line(if intro(h.body){[GİRİŞ]}else{[SONUÇ]})
    } else {block(width:100%,text(size:14pt,weight:"bold",[#n. BÖLÜM: #upper-tr(plain(h.body))]))}
  }
  show heading.where(level:2).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5)): h=>{
    let ns=counter(heading).at(h.location())
    block(width:100%,sticky:true,above:18.7pt,below:18.7pt,[
      #if ns.first()>0{numbering("1.1.",..ns)} #h.body
    ])
  }
  show ref: it=> {
    if it.element!=none and it.element.func()==heading and it.element.numbering==none {link(it.target,it.element.body)} else {it}
  }
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show quote.where(block:true): set block(inset:(left:1cm,right:1cm))
  show quote.where(block:true): set text(size:11pt)
  show table: set text(size:11pt)
  set table(inset:4pt,align:left+top)
  show figure.where(kind:table): set figure(supplement:[Tablo],numbering:"1")
  show figure.where(kind:image): set figure(supplement:[Şekil],numbering:"1")
  show figure.caption: set text(size:12pt,weight:"regular")
  show figure.caption: set align(center)
  show figure.caption: c=>block(width:100%,align(center,[#strong(c.supplement) #strong(c.counter.display(c.numbering)): #c.body]))
  show figure.where(kind:table): set figure.caption(position:bottom)
  show figure.where(kind:image): set figure.caption(position:bottom)
  if has("introduction") {
    major([GİRİŞ])
    {set heading(numbering:none,outlined:false);show heading.where(level:1):h=>h.body;slot("introduction")}
  }
  slot("body")
  if has("conclusion"){next();major([SONUÇ]);slot("conclusion")}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    next()
    {show heading.where(level:1):h=>h.body;major([KAYNAKÇA])}
    render-bib(slot("bibliography"),size:12pt,leading:1.8pt,entry-spacing:12pt,hanging-indent:1.25cm)
  }
  if has("appendix") {
    next()
    {show heading.where(level:1):h=>h.body;major([EK])}
    set heading(numbering:"1",outlined:false)
    show heading.where(level:1):h=>{let n=counter(heading).at(h.location()).first();if n>1{next()};block(width:100%,above:18.7pt,below:18.7pt,sticky:true,[Ek #n: #h.body])}
    counter(heading).update(0)
    slot("appendix")
  }
  if named and (has("vita") or get("undergrad_university")!="") {
    next()
    {show heading.where(level:1):h=>h.body;major([ÖZGEÇMİŞ])}
    if has("vita"){slot("vita")}else{
      text(size:11pt,table(columns:(2fr,5fr),align:left+top,stroke:.4pt,inset:3pt,
        table.cell(colspan:2,fill:luma(220),[Ad Soyad: #strong(display-name(name))]),
        table.cell(colspan:2,align:center,fill:luma(220),[Eğitim Bilgileri]),
        table.cell(colspan:2,align:center,fill:luma(220),[Lisans]),
        [Üniversite],get("undergrad_university"),
        [Fakülte],get("undergrad_faculty"),
        [Bölümü],get("undergrad_department"),
        ..if doctoral {(table.cell(colspan:2,align:center,fill:luma(220),[Yüksek Lisans]),[Üniversite],get("masters_university"),[Enstitü Adı],get("masters_institute"),[Anabilim Dalı],get("masters_department"),[Programı],get("masters_program"))}else{()},
        table.cell(colspan:2,align:center,fill:luma(220),[Makale ve Bildiriler]),
        table.cell(colspan:2,slot("publications")),
      ))
    }
  }
}
