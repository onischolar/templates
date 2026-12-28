#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")={
    let value=meta.at(k,default:d)
    if value==none{if d==none{""}else{str(d)}}else{str(value)}
  }
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let named=not meta.is_blind
  let printed=g("output_mode",d:"digital")=="print"
  let phd=g("degree_type",d:"master")=="doctor"
  let degree=if phd{"Doktora Tezi"}else{"Yüksek Lisans Tezi"}
  let degree-en=if phd{"PhD Thesis"}else{"MSc Thesis"}
  let names=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let up(x)=upper(x.replace("i","İ").replace("ı","I"))
  let upc(x)=if x.has("text"){up(x.text)}else if x.has("children"){x.children.map(upc).join()}else{upper(x)}
  let titlecase(c)=if c.has("text"){
    c.text.split(" ").map(w=>if w==""{w}else{up(w.clusters().first())+w.clusters().slice(1).join()}).join(" ")
  }else if c.has("children"){c.children.map(titlecase).join()}else{c}
  let next()=pagebreak(weak:true)
  let center-text(c,size:12pt,weight:"regular")=block(width:100%,above:0pt,below:0pt,{set par(justify:false,first-line-indent:0pt);align(center,text(size:size,weight:weight,c))})
  let identity()=stack(dir:ttb,spacing:8.7pt,
    center-text([T.C.]),center-text([EGE ÜNİVERSİTESİ]),center-text([Fen Bilimleri Enstitüsü]))
  let cover-field(y,h,c,size:12pt,weight:"regular",width:100%)=place(top+center,dy:y,block(width:width,height:h,above:0pt,below:0pt,align(center+horizon,text(size:size,weight:weight,c))))
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,size:12pt,lang:"tr",fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:5cm,right:2cm,y:2.5cm),numbering:none)
  set par(leading:6pt,spacing:18pt,first-line-indent:(amount:1cm,all:true),justify:true)
  {
    set page(margin:(left:4.8cm,right:2cm,top:2.5cm,bottom:2cm))
    set par(first-line-indent:0pt,justify:false)
    let emblem(k)=if has(k){
      show figure:set figure(outlined:false)
      show figure:f=>f.body
      show image:set image(height:18mm)
      s(k)
    }
    place(top+left,dx:-2.5cm,dy:5mm,emblem("cover-logo"))
    place(top+right,dy:5mm,emblem("institute-logo"))
    place(top+center,dy:30pt,identity())
    cover-field(230pt,100pt,up(meta.title),size:16pt,weight:"bold",width:13cm)
    place(top+right,dx:2cm,dy:374pt,
      block(width:if phd{360pt}else{374pt},height:37pt,
        fill:if phd{gradient.linear(rgb("#0039d8"),rgb("#b4c6e8"))}else{gradient.linear(rgb("#5a93cd"),rgb("#dce8f3"))},
        stroke:(bottom:1pt+rgb("#b3bbc9")),inset:(left:49pt),
        align(left+horizon,text(fill:white,size:14pt,weight:"bold",degree))))
    cover-field(if phd{480pt}else{489pt},62pt,names,size:14pt)
    cover-field(if phd{580pt}else{589pt},50pt,g("department"))
    cover-field(if phd{672pt}else{681pt},37pt,stack(dir:ttb,spacing:4.8pt,[İzmir],g("year")))
    v(1pt,weak:false)
    next()
  }
  counter(figure.where(kind:image)).update(0)
  counter(page).update(2)
  metadata("ege-inner")
  {
    set par(first-line-indent:0pt,justify:false)
    place(top+center,dy:49pt,identity())
    cover-field(180pt,100pt,up(meta.title),size:16pt,weight:"bold",width:13cm)
    cover-field(328pt,64pt,names,size:14pt)
    if named{
      cover-field(431pt,65pt,stack(dir:ttb,spacing:6pt,
        if g("advisor")!=""{[Danışman(lar) : #g("advisor")]},
        if g("coadvisor")!=""{g("coadvisor")}))
    }
    cover-field(552pt,65pt,stack(dir:ttb,spacing:4.8pt,g("department"),g("program",d:degree)))
    cover-field(685pt,40pt,stack(dir:ttb,spacing:4.8pt,[İzmir],g("year")))
    v(1pt,weak:false)
    next()
  }
  set heading(numbering:none)
  show heading:set text(size:13pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:0pt,below:18pt,sticky:true)
  let title-head(c,listed:true)=align(center,heading(level:1,numbering:none,outlined:listed,c))
  let leaf()={next();v(1pt,weak:false);pagebreak()}
  if named and printed{
    metadata("ege-approval")
    if has("approval"){s("approval")}else{
      [#names tarafından #degree olarak sunulan “#meta.title” başlıklı bu çalışma EÜ Lisansüstü Eğitim ve Öğretim Yönetmeliği ile EÜ Fen Bilimleri Enstitüsü Eğitim ve Öğretim Yönergesi’nin ilgili hükümleri uyarınca tarafımızdan değerlendirilerek savunmaya değer bulunmuş ve #g("defense_date") tarihinde yapılan tez savunma sınavında aday oybirliği/oyçokluğu ile başarılı bulunmuştur.]
      let members=g("committee").split("\n").filter(x=>x!="")
      set par(first-line-indent:0pt)
      grid(columns:(32mm,7pt,1fr,25mm),align:left+top,row-gutter:18pt,
        [Jüri Üyeleri:],[],[],[İmza],
        [Jüri Başkanı],[:],g("chair"),line(length:25mm),
        [Raportör Üye],[:],members.at(0,default:""),line(length:25mm),
        [Üye],[:],members.at(1,default:""),line(length:25mm))
    }
    leaf()
  }
  if named{
    metadata("ege-ethics")
    center-text([EGE ÜNİVERSİTESİ FEN BİLİMLERİ ENSTİTÜSÜ],size:13pt,weight:"bold")
    v(18pt)
    center-text([ETİK KURALLARA UYGUNLUK BEYANI],size:13pt,weight:"bold")
    v(36pt)
    if has("declaration"){s("declaration")}else{
      [EÜ Lisansüstü Eğitim ve Öğretim Yönetmeliğinin ilgili hükümleri uyarınca #degree olarak sunduğum “#meta.title” başlıklı bu tezin kendi çalışmam olduğunu, sunduğum tüm sonuç, doküman, bilgi ve belgeleri bizzat ve bu tez çalışması kapsamında elde ettiğimi, bu tez çalışmasıyla elde edilmeyen bütün bilgi ve yorumlara atıf yaptığımı ve bunları kaynaklar listesinde usulüne uygun olarak verdiğimi, tez çalışması ve yazımı sırasında patent ve telif haklarını ihlal edici bir davranışımın olmadığını, bu tezin herhangi bir bölümünü bu üniversite veya diğer bir üniversitede başka bir tez çalışması içinde sunmadığımı, bu tezin planlanmasından yazımına kadar bütün safhalarda bilimsel etik kurallarına uygun olarak davrandığımı ve aksinin ortaya çıkması durumunda her türlü yasal sonucu kabul edeceğimi beyan ederim.]
    }
    if printed{
      v(36pt)
      align(right,stack(dir:ttb,spacing:18pt,g("declaration_date"),[İmzası],line(length:65pt),names))
      leaf()
    }else{next()}
  }
  let initial=if printed and named{7}else if named{4}else{3}
  let folio(kind)=context {
    counter(footnote).update(0)
    let p=here().page()
    let start=query(metadata.where(value:if kind=="i"{"ege-front"}else{"ege-body"})).first().location().page()
    let num=if kind=="i"{numbering("i",p - start + initial)}else{str(p - start + 1)}
    if not query(metadata.where(value:"ege-blank")).any(m=>m.location().page()==p){
      place(top+center,dx:-1.5cm,dy:16.35pt,text(size:12pt,num))
    }
  }
  set page(numbering:"i",header:folio("i"),footer:none,header-ascent:13.5mm)
  counter(page).update(initial)
  metadata("ege-front")
  let end-front(verso:false)={
    next()
    if verso and printed{
      metadata("ege-blank")
      v(1pt,weak:false)
      pagebreak()
    }
  }
  let abstract(en:false)={
    title-head(if en{[ABSTRACT]}else{[ÖZET]})
    center-text(if en{upper(g("title_en",d:meta.title))}else{up(meta.title)},weight:"bold")
    v(18pt)
    if named{center-text(g("author_citation",d:names))}
    v(18pt)
    center-text(if en{[#degree-en#if g("department_en")!=""{[, #g("department_en")]}]}else{[#degree#if g("department")!=""{[, #g("department")]}]})
    if named {
      v(18pt)
      center-text(if en{[Supervisor: #g("advisor_en",d:g("advisor"))]}else{[Tez Danışmanı: #g("advisor")]})
      if g("coadvisor")!=""{center-text(if en{[Co-supervisor: #g("coadvisor_en",d:g("coadvisor"))]}else{[İkinci Tez Danışmanı: #g("coadvisor")]})}
    }
    v(18pt)
    context {
      let body=query(metadata.where(value:"ege-body")).first().location().page()
      let last=query(metadata.where(value:"ege-end")).first().location().page()
      center-text(if en{[#g("date_en")#if g("date_en")!=""{[, ]}#(last - body + 1) pages]}else{[#g("date_month")#if g("date_month")!=""{[, ]}#(last - body + 1) sayfa]})
    }
    v(18pt)
    s(if en{"abstract-en"}else{"abstract"})
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{parbreak();[#if en{[Keywords:]}else{[Anahtar sözcükler:]} #kw.join(", ").]}
    end-front(verso:true)
  }
  if has("abstract"){abstract()}
  if has("abstract-en"){abstract(en:true)}
  if named and has("preface"){
    title-head([ÖNSÖZ]);s("preface")
    v(18pt)
    grid(columns:(1fr,1fr),align:(left+top,right+top),[İZMİR\ #g("preface_date")],names)
    end-front(verso:true)
  }
  let ch=state("ege-chapter","")
  let folio-for(loc)={
    let origin=query(metadata.where(value:"ege-body")).first().location().page()
    let pre=query(metadata.where(value:"ege-front")).first().location().page()
    let page=loc.page()
    if page>=origin{str(page - origin + 1)}
    else if page>=pre{numbering("i",page - pre + initial)}
    else{numbering("i",page)}
  }
  // Native repeating grid headers display the prescribed continuation heading.
  // This grid is an index, not a wrapper around a manuscript table.
  let index(t,key,rows)={
    context {
      metadata("ege-index-"+key)
      let header()=context {
        let first=query(metadata.where(value:"ege-index-"+key)).first().location().page()
        center-text(if here().page()>first{[#t (devam)]}else{t},size:13pt,weight:"bold")
        v(30pt)
        grid(columns:(1fr,1fr),align:(left,right),underline(if key=="fig"{[Şekil]}else if key=="tab"{[Tablo]}else{[]}),underline([Sayfa]))
        v(24pt)
      }
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      grid(columns:1,stroke:none,inset:0pt,row-gutter:24pt,
        grid.header(repeat:true,header()),
        ..rows)
    }
    next()
  }
  let entry(body,loc,number:true)=link(loc,block(width:100%,[
    #body #box(width:1fr,repeat[.]) #if number{folio-for(loc)}
  ]))
  context if query(heading.where(outlined:true)).len()>0{
    let loc(k)=query(metadata.where(value:k)).first(default:none)
    let extra=()
    if loc("ege-inner")!=none{extra.push(entry([İÇ KAPAK],loc("ege-inner").location()))}
    if loc("ege-approval")!=none{extra.push(entry([KABUL ONAY SAYFASI],loc("ege-approval").location()))}
    if loc("ege-ethics")!=none{extra.push(entry([ETİK KURALLARA UYGUNLUK BEYANI],loc("ege-ethics").location()))}
    let hs=query(heading.where(outlined:true)).filter(h=>h.level<=3)
    let index-rows=()
    for (key,t) in (("toc",[İÇİNDEKİLER]),("fig",[ŞEKİLLER DİZİNİ]),("tab",[TABLOLAR DİZİNİ])){
      let m=loc("ege-index-"+key)
      if m!=none{index-rows.push(entry(t,m.location()))}
    }
    let front-loc=query(metadata.where(value:"ege-body")).first().location().page()
    let rows=hs.map(h=>{
      let prefix=if h.numbering==none{[]}else if h.level==1 and h.numbering=="A.1"{[Ek Açıklamalar-#numbering(h.numbering,..counter(heading).at(h.location())) ]}else if h.level==1{[#numbering(h.numbering,..counter(heading).at(h.location())). ]}else{[#numbering(h.numbering,..counter(heading).at(h.location())) ]}
      entry([#prefix#if h.level==1{upc(h.body)}else if h.level==2{titlecase(h.body)}else{h.body}],h.location(),number:h.body!=[EKLER])
    })
    let front-count=hs.filter(h=>h.location().page() < front-loc and h.body!=[SİMGELER VE KISALTMALAR DİZİNİ]).len()
    index([İÇİNDEKİLER],"toc",extra+rows.slice(0,front-count)+index-rows+rows.slice(front-count))
  }
  let list(t,key,kind)=context {
    let target=query(figure.where(kind:kind,outlined:true))
    if target.len()>0{
      index(t,key,target.map(f=>entry([#ch.at(f.location()).#counter(figure.where(kind:kind)).at(f.location()).first(). #f.caption.body],f.location())))
    }
  }
  list([ŞEKİLLER DİZİNİ],"fig",image)
  list([TABLOLAR DİZİNİ],"tab",table)
  if has("symbols"){title-head([SİMGELER VE KISALTMALAR DİZİNİ]);s("symbols");next()}
  set page(numbering:"1",header:folio("1"))
  counter(page).update(1)
  metadata("ege-body")
  counter(heading).update(0)
  let num(n)={let c=ch.get();if c==""{str(n)}else{[#c.#n]}}
  let reset(c)={
    ch.update(c)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  set figure(numbering:num,gap:18pt)
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,context {
    let c=it.counter.display(it.numbering)
    [#it.supplement #c. #it.body#if not repr(it.body).contains(".]"){[.]}]
  }))
  show figure:set block(above:18pt,below:18pt)
  set table(align:left+top)
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:1pt,spacing:1pt)
  show table.cell:it=>align(left+top,it)
  set footnote.entry(gap:12pt,clearance:18pt,separator:line(length:50%,stroke:.5pt),indent:0.6cm)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt)
  show quote.where(block:true):it=>block(inset:(x:1cm),{set text(font:("Arial",)+latin-sans,size:10pt);set par(first-line-indent:0pt,leading:2pt,spacing:2pt);it.body})
  set math.equation(numbering:n=>[(#num(n))],supplement:[Denklem])
  {
    set heading(numbering:"1.1")
    show heading:set block(above:18pt,below:18pt,sticky:true)
    show heading.where(level:1):h=>{
      next()
      let n=counter(heading).at(h.location()).first()
      reset(str(n))
      text(size:13pt,weight:"bold",[#n. #upc(h.body)])
    }
    show heading.where(level:2):h=>text(size:13pt,weight:"bold",[#numbering(h.numbering,..counter(heading).at(h.location())) #titlecase(h.body)])
    show heading.where(level:4):h=>underline(h)
    s("body")
  }
  if has("appendix"){
    next()
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Ek Açıklamalar])
    show heading.where(level:1):h=>{
      next()
      let n=counter(heading).at(h.location()).first()
      reset(numbering("A",n))
      align(center,block(width:100%,text(size:13pt,weight:"bold",[Ek Açıklamalar-#numbering("A",n)\ #upc(h.body)])))
    }
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1)[Ek Açıklamalar]}
    a
  }
  if has("bibliography"){
    next()
    {
      set page(margin:(left:5cm,right:2cm,top:106pt,bottom:2.5cm),header:context{
        folio("1")
        let first=query(metadata.where(value:"ege-bib-start")).first().location().page()
        if here().page()>first{
          place(top+center,dy:73pt,text(size:13pt,weight:"bold",[KAYNAKLAR DİZİNİ (devam)]))
        }
      })
      metadata("ege-bib-start")
      place(top+center,dy:-33pt,title-head([KAYNAKLAR DİZİNİ]))
      render-bib(s("bibliography"),size:12pt,leading:2pt,entry-spacing:12pt,hanging-indent:1cm)
      next()
    }
  }
  if named and has("acknowledgements"){next();title-head([TEŞEKKÜR]);s("acknowledgements")}
  if named and has("biography"){next();title-head([ÖZGEÇMİŞ]);s("biography")}
  metadata("ege-end")
  if has("attachments"){
    next()
    set page(header:none,numbering:none)
    title-head([EKLER])
    s("attachments")
  }
}
