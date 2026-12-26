#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let info(k)=if meta.at(k,default:none)==none{""}else{str(meta.at(k))}
  let named=not meta.is_blind
  let private(k)=if named{info(k)}else{""}
  let doctor=info("degree_type")=="doctor"
  let paper=info("submission")=="print"
  let degree=if doctor{[Doktora Tezi]}else{[Yüksek Lisans Tezi]}
  let up(t)=upper(t.replace("i","İ").replace("ı","I"))
  let name(t)={
    let a=t.split(" ")
    if a.len()>1{a.slice(0,-1).join(" ")+" "+upper(a.last())}else{t}
  }
  let student=if named{meta.authors.map(a=>name(a.name)).join(", ")}else{""}
  let mark(on)=box(width:8pt,height:8pt,baseline:0pt,{rect(width:8pt,height:8pt,stroke:.55pt);if on{place(top+left,dx:1pt,dy:1pt,line(start:(0pt,3pt),end:(2pt,5pt),stroke:.8pt));place(top+left,dx:3pt,dy:1pt,line(start:(0pt,5pt),end:(4pt,0pt),stroke:.8pt))}})
  let fresh()=pagebreak(weak:true)
  let lead=8.7pt
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"tr",region:"TR",size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead+6pt,first-line-indent:(amount:1cm,all:true))
  set page(paper:"a4",margin:(left:4cm,right:2.5cm,top:2.5cm,bottom:2.5cm),numbering:none)
  show link:set text(fill:black)
  let cl(c,bold:false,size:12pt)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  // University and graduate institute images are legally supplied by the user.
  let logo(k,w,h,alt)=block(width:100%,height:h,align(center+horizon,{
    show image:set image(width:w,alt:alt)
    set figure(numbering:none,outlined:false)
    show figure:f=>f.body
    if has(k){s(k)}
  }))
  let school()={
    cl([T.C.],bold:true)
    cl([ONDOKUZ MAYIS ÜNİVERSİTESİ],bold:true)
    cl([LİSANSÜSTÜ EĞİTİM ENSTİTÜSÜ],bold:true)
    cl([#up(info("department")) ANA BİLİM DALI],bold:true)
    if info("program")!=""{cl(up(info("program")),bold:true)}
  }
  let cover(inner:false)={
    if not inner{logo("logo",5cm,5cm,"Ondokuz Mayıs Üniversitesi");v(1cm)}
    school()
    if inner{v(8pt);logo("institute-logo",5cm,2cm,"Ondokuz Mayıs Üniversitesi Lisansüstü Eğitim Enstitüsü")}
    v(1fr)
    cl(up(meta.title),bold:true,size:14pt)
    v(1fr)
    cl(degree)
    v(1.5cm)
    cl(student,bold:true,size:14pt)
    v(1.3cm)
    cl([Danışman])
    cl(private("advisor"),bold:true)
    if named and info("coadvisor")!=""{
      v(8pt)
      cl([II. Danışman])
      cl(private("coadvisor"),bold:true)
    }
    v(1fr)
    if inner and named and info("funding")!=""{
      set par(first-line-indent:0pt,leading:2pt,justify:true)
      info("funding")
      v(12pt)
    }
    cl([SAMSUN],bold:true)
    cl(info("year"),bold:true)
  }
  cover()
  fresh()
  if paper{block(height:1pt);pagebreak()}
  cover(inner:true)
  fresh()
  counter(page).update(1)
  set page(numbering:"i",footer:none)
  let front(t,outlined:true)={
    set heading(numbering:none)
    show heading:set block(above:0pt,below:12pt,sticky:true)
    show heading:set text(size:14pt,weight:"bold")
    align(center,heading(level:1,outlined:outlined,t))
  }
  front([TEZ KABUL VE ONAYI])
  if named{
    if has("approval"){s("approval")}else{
      [#student tarafından, #private("advisor") danışmanlığında hazırlanan “#meta.title” başlıklı bu çalışma, jürimiz tarafından #private("defense_date") tarihinde yapılan sınav sonucunda #if private("jury_vote")=="unanimous"{[oy birliği]}else if private("jury_vote")=="majority"{[oy çokluğu]} ile #degree olarak kabul edilmiştir.]
      v(14pt)
      let row(x)=x.split(" | ")
      let members=(private("chair"),)+private("committee").split("\n").filter(x=>x!="")
      set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
      set text(size:11pt)
      table(columns:(auto,1fr,2.6cm),stroke:none,inset:(x:5pt,y:5pt),align:left+top,
        table.header([],strong[Unvanı Adı Soyadı#linebreak() Üniversitesi#linebreak() Ana Bilim/Ana Sanat Dalı],strong[Sonuç],table.hline()),
        ..range(if doctor{5}else{3}).map(i=>{
          let v=row(members.at(i,default:""))
          let result=v.at(3,default:"")
          (strong(if i==0{[Başkan]}else{[Üye]}),
            block({v.at(0,default:"");linebreak();v.at(1,default:"");linebreak();v.at(2,default:"")}),
            block({[#mark(result=="Kabul") Kabul];linebreak();[#mark(result=="Ret") Ret]}),
            table.hline())
        }).flatten())
      v(14pt)
      [Bu tez, Enstitü Yönetim Kurulunca belirlenen ve yukarıda adları yazılı jüri üyeleri tarafından uygun görülmüştür.]
      v(1fr)
      cl(private("director"),bold:true)
      cl([Enstitü Müdürü])
    }
  }else{[Kör değerlendirme nüshasında kimlik bilgileri çıkarılmıştır.]}
  fresh()
  front([BİLİMSEL ETİĞE UYGUNLUK BEYANI])
  if named{
    if has("ethics"){s("ethics")}else{[Hazırladığım #degree çalışmasının bütün aşamalarında bilimsel etiğe ve akademik kurallara riayet ettiğimi, çalışmada doğrudan veya dolaylı olarak kullandığım her alıntıya kaynak gösterdiğimi ve yararlandığım eserlerin Kaynaklar’da gösterilenlerden oluştuğunu, her unsurun enstitü yazım kılavuzuna uygun yazıldığını ve TÜBİTAK Araştırma ve Yayın Etiği Kurulu Yönetmeliği’nin 3. bölüm 9. maddesinde belirtilen durumlara aykırı davranılmadığını taahhüt ve beyan ederim.]}
    v(6pt)
    [Etik Kurul Gerekli mi?]
    linebreak()
    [#mark(private("ethics_required")=="yes") Evet (Gerekli ise ekler kısmına ekleyiniz)]
    linebreak()
    [#mark(private("ethics_required")=="no") Hayır]
    v(1fr)
    align(right,block({set par(first-line-indent:0pt,justify:false);private("ethics_date");linebreak();student}))
  }else{[Kör değerlendirme nüshasında kimlik bilgileri çıkarılmıştır.]}
  v(20pt)
  front([TEZ ÇALIŞMASI ÖZGÜNLÜK RAPORU BEYANI],outlined:false)
  if named{
    [Tez Başlığı: #up(meta.title)]
    parbreak()
    [Yukarıda başlığı belirtilen tez çalışması için #private("report_date") tarihinde intihal tespit programından alınmış olan özgünlük raporu sonucunda;]
    v(6pt)
    grid(columns:(auto,auto,1fr),column-gutter:4pt,align:left+top,
      [Benzerlik oranı],[:],[#if private("similarity")!=""{[% #private("similarity")]}],
      [Tek kaynak oranı],[:],[#if private("single_source")!=""{[% #private("single_source")]}])
    v(1fr)
    align(right,block({set par(first-line-indent:0pt,justify:false);private("report_date");linebreak();private("advisor")}))
  }
  fresh()
  counter(page).update(3)
  set page(numbering:"i",number-align:center+bottom,footer:auto)
  let summary(en:false)={
    set par(first-line-indent:(amount:1cm,all:true),leading:1.8pt,spacing:7.8pt,justify:true)
    front(if en{[ABSTRACT]}else{[ÖZET]})
    cl(if en{upper(info("title_en"))}else{up(meta.title)},bold:true)
    cl(student)
    cl(if en{[Ondokuz Mayıs University]}else{[Ondokuz Mayıs Üniversitesi]})
    cl(if en{[Institute of Graduate Studies]}else{[Lisansüstü Eğitim Enstitüsü]})
    cl(if en{[Department of #info("department_en")]}else{[#info("department") Ana Bilim Dalı]})
    if info(if en{"program_en"}else{"program"})!=""{cl(info(if en{"program_en"}else{"program"}))}
    cl(if en{[#if doctor{[Doctorate]}else{[Master]}, #info("month_en")/#info("year")]}else{[#if doctor{[Doktora]}else{[Yüksek Lisans]}, #info("month")/#info("year")]})
    cl(if en{[Supervisor: #private("advisor_en")]}else{[Danışman: #private("advisor")]})
    if named and info("coadvisor")!=""{cl(if en{[Co-supervisor: #if private("coadvisor_en")!=""{private("coadvisor_en")}else{private("coadvisor")}]}else{[II. Danışman: #private("coadvisor")]})}
    v(12pt)
    s(if en{"abstract-en"}else{"abstract"})
    v(12pt)
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{
      set par(first-line-indent:0pt,justify:false)
      [#strong(if en{[Keywords:]}else{[Anahtar Sözcükler:]}) #kw.join(", ")]
    }
  }
  if s("abstract") not in (none,[],[ ]) or meta.keywords_list.len()>0 {summary()}
  if s("abstract-en") not in (none,[],[ ]) or meta.keywords_en_list.len()>0 {
    fresh()
    {set text(lang:"en");summary(en:true)}
  }
  if named and has("acknowledgements"){
    fresh()
    front([ÖN SÖZ VE TEŞEKKÜR])
    s("acknowledgements")
    align(right,student)
  }
  fresh()
  front([İÇİNDEKİLER])
  let as-text(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(as-text).join()}else{""}
  {
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:1.5pt,inset:(left:(e.level - 1)*5mm),{
      let k=e.element
      let t=if e.level==1{strong(up(as-text(k.body)))}else{e.body()}
      [#if k.numbering!=none{e.prefix()} #t #box(width:1fr,repeat[.]) #e.page()]
    }))
    outline(title:none,depth:5)
  }
  if has("symbols") or has("abbreviations"){
    fresh()
    front([SİMGELER VE KISALTMALAR])
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    s("symbols")
    if has("abbreviations") and has("symbols"){parbreak()}
    s("abbreviations")
  }
  context{
    for (label,kind) in (([ŞEKİLLER DİZİNİ],image),([TABLOLAR DİZİNİ],table)){
      if query(figure.where(kind:kind,outlined:true)).len()>0{
        fresh()
        front(label)
        set par(first-line-indent:0pt,leading:1.8pt,spacing:12pt)
        outline(title:none,target:figure.where(kind:kind))
      }
    }
  }
  fresh()
  counter(page).update(1)
  set page(numbering:"1",footer:context{
    let p=here().page()
    if not query(<omu-chapter>).any(x=>x.location().page()==p){align(center,counter(page).display("1"))}
  })
  counter(heading).update(0)
  set heading(numbering:"1.1.")
  let app=state("omu-appendix",false)
  let start-chapter()={
    fresh()
    [#metadata(none)<omu-chapter>]
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:12pt)
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    align(center,[#c.supplement #c.counter.display(c.numbering). #c.body])
  })
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  show figure.where(kind:table):f=>context{
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header or not oni-exceeds-page(t,share:.9){f}else{
      let n=t.columns.len()
      let w=if t.columns.all(x=>x==auto){145mm}else{measure(t,width:145mm).width}
      set table(stroke:(_,y)=>if y==0{(bottom:.5pt)})
      show table.cell:c=>context{
        let cont=c.y==0 and here().page()>f.location().page()
        let cap=if cont{block(width:w,above:0pt,below:0pt,{
          set par(first-line-indent:0pt,leading:1.8pt,justify:false)
          let ch=counter(heading).at(f.location()).first()
          let num=f.caption.counter.at(f.location()).first()
          align(left,[Tablo #if app.at(f.location()){[Ek ]}#ch.#num. (devam)])
        })}else{[]}
        let gap=if cont{measure(cap,width:w).height+12pt}else{0pt}
        block(width:if t.columns.all(x=>x==auto){w*c.colspan/n}else{auto},above:0pt,below:0pt,{
          if c.y==0 and c.x==0{
            if cont{place(top+left,pdf.artifact(cap))}
            place(top+left,dy:gap,line(length:w,stroke:.7pt))
          }
          if cont{v(gap,weak:false)}
          c
        })
      }
      f
    }
  }
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:[Denklem])
  show math.equation.where(block:true):set block(above:12pt,below:12pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:0pt,justify:true)
  show quote.where(block:true):q=>block(inset:(left:2cm,right:1cm),above:12pt,below:12pt,{
    set text(size:10pt)
    set par(first-line-indent:(amount:.5cm,all:true),leading:1.8pt,spacing:7.8pt,justify:true)
    q.body
  })
  {
    show heading:h=>{
      if h.level==1{start-chapter()}
      block(width:100%,above:6pt,below:6pt,sticky:true,{
        set text(size:if h.level==1{14pt}else{12pt},weight:"bold")
        set par(first-line-indent:0pt,justify:true,leading:lead)
        [#box(width:1cm)#numbering(h.numbering,..counter(heading).at(h.location())) #if h.level==1{up(as-text(h.body))}else{h.body}]
      })
    }
    s("body")
  }
  let endtitle(t)={
    start-chapter()
    set heading(numbering:none)
    show heading:set block(width:100%,above:6pt,below:6pt,sticky:true)
    heading(level:1,t)
  }
  if has("bibliography") or has("bib_manual"){
    endtitle([KAYNAKLAR])
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:1.8pt,spacing:7.8pt,justify:true)
    if has("bibliography"){render-bib(s("bibliography"),size:11pt,leading:1.8pt,entry-spacing:6pt,hanging-indent:1cm)}else{s("bib_manual")}
  }
  if has("appendix"){
    endtitle([EKLER])
    app.update(true)
    counter(heading).update(0)
    set heading(numbering:"Ek 1.")
    set figure(numbering:n=>[Ek #counter(heading).get().first().#n])
    set math.equation(numbering:n=>[(Ek #counter(heading).get().first().#n)])
    show heading.where(level:1):h=>{
      let n=counter(heading).at(h.location()).first()
      if n>1{start-chapter()}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      block(width:100%,above:6pt,below:6pt,sticky:true,strong([#numbering(h.numbering,n) #h.body]))
    }
    s("appendix")
  }
  if named and has("ethics-approval"){endtitle([ETİK KURUL KARARI]);s("ethics-approval")}
  if named and (has("cv") or has("vita")){
    endtitle([ÖZ GEÇMİŞ])
    set par(first-line-indent:0pt,leading:1.8pt,spacing:7.8pt)
    if has("cv"){s("cv")}else{s("vita")}
    if private("orcid")!=""{parbreak();[*ORCID ID:* #private("orcid")]}
  }
  if paper{
    fresh()
    set page(numbering:none,footer:none,header:none)
    block(height:1pt)
  }
}
