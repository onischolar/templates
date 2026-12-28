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
  let degree-en=if phd{"PhD"}else{"Master"}
  let print=g("version",d:"electronic")=="paper"
  let mixed=g("heading_style",d:"decimal")=="mixed"
  let up(x)=upper(x.replace("i","İ").replace("ı","I"))
  let upc(c)=if c.has("text"){up(c.text)}else if c.has("children"){c.children.map(upc).join()}else{upper(c)}
  let plain(c)=if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join()}else{""}
  let intro(c)=up(plain(c)) in ("GİRİŞ","INTRODUCTION","INTRODUCTİON")
  let closing(c)=up(plain(c)) in ("SONUÇ","SONUÇLAR","SONUÇ VE ÖNERİLER","CONCLUSION","CONCLUSİON")
  let hnum(..ns)={
    let n=ns.pos()
    if mixed{numbering(("I.","A.","1.","a.").at(n.len()-1,default:"1."),n.last())}else{numbering("1.1.",..n)}
  }
  let next()=pagebreak(weak:true)
  let lead=8.7pt
  let cl(c,size:12pt,bold:false)=block(width:100%,above:0pt,below:0pt,{
    set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  })
  let logo(w)=block(width:w,height:w,align(center+horizon,{ // Supply a legally authorised image in slot:logo.
    show image:set image(width:w,alt:"Bursa Uludağ Üniversitesi")
    set figure(numbering:none,outlined:false)
    show figure:f=>f.body
    if has("logo"){s("logo")}
  }))
  set text(font:latin-serif,size:12pt,lang:"tr",region:"TR",fill:black,top-edge:1em,bottom-edge:0pt)
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:(left:40mm,right:20mm,top:30mm,bottom:30mm),numbering:none)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:0pt)
  let cover(inner:false)={
    align(center,logo(37mm))
    v(56pt)
    cl([T.C.],size:14pt,bold:true)
    cl([BURSA ULUDAĞ ÜNİVERSİTESİ],size:14pt,bold:true)
    cl([SOSYAL BİLİMLER ENSTİTÜSÜ],size:14pt,bold:true)
    cl(up(g("department")),size:14pt,bold:true)
    if g("discipline")!=""{cl(up(g("discipline")),size:14pt,bold:true)}
    v(85pt)
    cl(up(meta.title),size:16pt,bold:true)
    v(1fr)
    cl(up(degree),size:14pt,bold:true)
    v(38pt)
    cl(names,bold:true)
    if inner and named{
      if g("orcid")!=""{cl([ORCID: #g("orcid")])}
      v(14pt)
      cl([Danışman:])
      cl(g("advisor"),bold:true)
    }
    v(1fr)
    cl([BURSA – #g("year")],bold:true)
    v(4pt)
  }
  cover()
  pagebreak()
  pagebreak()
  cover(inner:true)
  next()
  if named{
    if has("approval"){s("approval")}else{
      cl([T. C.],bold:true)
      cl([BURSA ULUDAĞ ÜNİVERSİTESİ],bold:true)
      cl([SOSYAL BİLİMLER ENSTİTÜSÜ MÜDÜRLÜĞÜNE],bold:true)
      v(20pt)
      [#g("department") #g("discipline") Bilim Dalı’nda #g("student_id") numaralı #names hazırladığı “#meta.title” başlıklı #degree ile ilgili savunma sınavı, #g("defense_date") günü #g("defense_time") saatleri arasında yapılmıştır. Alınan cevaplar sonunda adayın #g("approval_result") olduğuna #g("approval_vote") ile karar verilmiştir.]
      v(72pt)
      let members=g("committee").split("\n").filter(x=>x!="")
      let cell(i)={
        let f=members.at(i,default:"").split("|")
        block(width:100%,align(center,stack(dir:ttb,spacing:4pt,if i==0{[Üye (Tez Danışmanı ve Sınav Komisyonu Başkanı)]}else{[Üye]},..f,if print{line(length:36mm,stroke:.5pt)}else{[]})))
      }
      grid(columns:(1fr,1fr),column-gutter:8mm,align:center+top,cell(0),cell(1))
      v(42pt)
      if phd{grid(columns:(1fr,1fr),column-gutter:8mm,align:center+top,cell(2),cell(3));v(42pt);align(center,cell(4))}else{align(center,cell(2))}
      v(1fr)
      align(right,g("defense_date"))
    }
    if has("similarity") or g("similarity")!=""{
      next()
      align(center,logo(18mm))
      cl([SOSYAL BİLİMLER ENSTİTÜSÜ],bold:true)
      cl([YÜKSEK LİSANS/DOKTORA İNTİHAL YAZILIM RAPORU],bold:true)
      if has("similarity"){s("similarity")}else{
        v(18pt)
        line(length:100%,stroke:.6pt)
        cl([BURSA ULUDAĞ ÜNİVERSİTESİ],bold:true)
        cl([SOSYAL BİLİMLER ENSTİTÜSÜ],bold:true)
        cl([#up(g("department")) BAŞKANLIĞI’NA],bold:true)
        v(12pt)
        align(right,[Tarih: #g("report_date")])
        [Tez Başlığı / Konusu: #meta.title]
        v(12pt)
        [Yukarıda başlığı gösterilen tez çalışmamın a) Kapak sayfası, b) Giriş, c) Ana bölümler ve d) Sonuç kısımlarından oluşan toplam #g("report_pages") sayfalık kısmına ilişkin, #g("report_date") tarihinde şahsım tarafından Turnitin programından alınmış olan özgünlük raporuna göre, tezimin benzerlik oranı #g("similarity")’tir.]
        v(12pt)
        [Uygulanan filtrelemeler:]
        [1- Kaynakça hariç]
        parbreak()
        [2- Alıntılar hariç/dahil]
        parbreak()
        [3- 5 kelimeden daha az örtüşme içeren metin kısımları hariç]
        v(12pt)
        [Bursa Uludağ Üniversitesi Sosyal Bilimler Enstitüsü Tez Çalışması Özgünlük Raporu Alınması ve Kullanılması Uygulama Esasları’nı inceledim ve bu Uygulama Esasları’nda belirtilen azami benzerlik oranlarına göre tez çalışmamın herhangi bir intihal içermediğini beyan ederim.]
        v(16pt)
        [Gereğini saygılarımla arz ederim.]
        v(24pt)
        align(right,[Tarih ve İmza])
        grid(columns:(40mm,1fr),align:left+top,[Adı Soyadı:],names,[Öğrenci No:],g("student_id"),[Anabilim Dalı:],g("department"),[Programı:],g("program"),[Statüsü:],degree)
        v(24pt)
        [Danışman: #g("advisor")]
      }
    }
    next()
    cl([Yemin Metni],bold:true)
    v(24pt)
    if has("ethics"){s("ethics")}else{
      [#degree olarak sunduğum “#meta.title” başlıklı çalışmanın bilimsel araştırma, yazma ve etik kurallarına uygun olarak tarafımdan yazıldığına ve tezde yapılan bütün alıntıların kaynaklarının usulüne uygun olarak gösterildiğine, tezimde intihal ürünü cümle veya paragraflar bulunmadığına şerefim üzerine yemin ederim.]
      v(54pt)
      align(right,[#g("declaration_date") #if print{[Tarih ve İmza]}])
      v(54pt)
      grid(columns:(42mm,1fr),column-gutter:3pt,row-gutter:10pt,align:left+top,[Adı Soyadı:],names,[Öğrenci No:],g("student_id"),[Anabilim Dalı:],g("department"),[Programı:],g("program"),[Tezin Türü:],degree)
    }
    next()
  }
  counter(page).update(1)
  set page(numbering:"i",footer:context align(center,counter(page).display("i")),footer-descent:10mm)
  set heading(numbering:none)
  show heading:h=>block(width:100%,above:0pt,below:lead+12pt,sticky:true,cl(h.body,size:14pt,bold:true))
  let front(t)={next();heading(level:1,t)}
  let abs(en:false)={
    next()
    {
      show heading:h=>v(0pt)
      heading(level:1,if en{[ABSTRACT]}else{[ÖZET]})
    }
    set text(font:latin-serif,size:12pt,weight:"bold")
    set par(leading:1.8pt,spacing:1.8pt,justify:false,first-line-indent:0pt)
    let labels=if en{([Name & surname],[University],[Institute],[Field],[Subfield],[Degree awarded],[Date of degree awarded],[Supervisor])}else{([Yazar adı soyadı],[Üniversite],[Enstitü],[Anabilim dalı],[Bilim dalı],[Tezin niteliği],[Mezuniyet tarihi],[Tez danışmanı])}
    let vals=(names,if en{[Bursa Uludağ University]}else{[Bursa Uludağ Üniversitesi]},if en{[Institute of Social Sciences]}else{[Sosyal Bilimler Enstitüsü]},if en{g("department_en",d:g("department"))}else{g("department")},if en{g("discipline_en",d:g("discipline"))}else{g("discipline")},if en{degree-en}else{degree},g("graduation_date"),if named{if en{g("advisor_en",d:g("advisor"))}else{g("advisor")}}else{""})
    table(columns:(46mm,1fr),stroke:(x,y)=>if y>0{(top:.4pt)},inset:3pt,align:left+top,..labels.zip(vals).flatten())
    v(22pt)
    let keys=if en{meta.keywords_en_list}else{meta.keywords_list}
    table(columns:(1fr,),stroke:.5pt,inset:6pt,align:left+top,
      table.cell(align:center,cl(if en{g("title_en",d:meta.title)}else{meta.title},bold:true)),
      context{
        let body={set par(justify:true,leading:1.8pt,spacing:1.8pt);s(if en{"abstract-en"}else{"abstract"})}
        let natural=measure(body,width:150mm - 12pt).height
        block(height:if natural>320pt{auto}else{320pt},breakable:true,body)
      },
      [#strong(if en{[Keywords:]}else{[Anahtar kelimeler:]}) #keys.join(", ")]
    )
  }
  if has("abstract"){abs()}
  if has("abstract-en"){abs(en:true)}
  if named and (has("acknowledgements") or has("funding")){
    front([ÖNSÖZ])
    set par(leading:1.8pt,spacing:1.8pt)
    if has("acknowledgements"){s("acknowledgements")}
    if has("funding"){parbreak();s("funding")}
  }
  front([İÇİNDEKİLER])
  {
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    show outline.entry:e=>link(e.element.location(),block(width:100%,above:0pt,below:3pt,inset:(left:(e.level - 1)*4mm),{
      let prefix=if e.element.numbering==hnum and (intro(e.element.body) or closing(e.element.body) or counter(heading).at(e.element.location()).first()==0){[]}else{e.prefix()}
      [#prefix #e.body() #box(width:1fr,repeat[.]) #e.page()]
    }))
    outline(title:none,depth:4)
  }
  let listfig(t,k)=context if query(figure.where(kind:k,outlined:true)).len()>0{
    front(t)
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    outline(title:none,target:figure.where(kind:k,outlined:true),indent:auto)
  }
  listfig([TABLOLAR],table)
  listfig([ŞEKİLLER],image)
  if has("abbreviations") or has("symbols"){
    front([KISALTMALAR])
    set par(leading:1.8pt,spacing:1.8pt)
    if has("abbreviations"){block(s("abbreviations"))}
    if has("symbols"){block(s("symbols"))}
  }
  next()
  set page(numbering:"1",footer:context align(center,counter(page).display("1")))
  counter(page).update(1)
  counter(heading).update(0)
  set text(font:if g("body_font",d:"serif")=="sans"{("Arial",)+latin-sans}else{latin-serif})
  set par(first-line-indent:0pt,leading:lead,spacing:lead+2*20.7pt,justify:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Tablo])
  show figure.where(kind:image):set figure(supplement:[Şekil])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
    align(left,[#strong[#c.supplement #c.counter.display(c.numbering).] #c.body])
  })
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  set table(align:left+top)
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:table):f=>context {
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header or not oni-exceeds-page(t,share:.9){f}else{
      let n=t.columns.len()
      let w=if t.columns.all(x=>x==auto){150mm}else{measure(t,width:150mm).width}
      set table(stroke:(_,y)=>if y==0{(bottom:.5pt)})
      show table.cell:c=>context {
        let cont=c.y==0 and here().page()>f.location().page()
        let cap=if cont{
          block(width:w,above:0pt,below:0pt,{
            set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
            align(left,[#strong[Tablo #f.caption.counter.at(f.location()).first() (Devam).] #f.caption.body])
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
  set math.equation(numbering:"(1)",supplement:[Denklem])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show quote.where(block:true):q=>block(inset:(x:1cm),q.body)
  {
    set heading(numbering:hnum)
    show heading:h=>{
      if h.level==1{
        next()
        if intro(h.body){counter(heading).update(0)}
        block(width:100%,above:0pt,below:lead+12pt,sticky:true,cl([#if not(intro(h.body) or closing(h.body)){hnum(..counter(heading).at(h.location()))} #upc(h.body)],size:14pt,bold:true))
      }else{
        block(width:100%,above:lead+12pt,below:lead,sticky:true,{
          set par(first-line-indent:0pt)
          align(left,text(weight:if h.level < 4{"bold"}else{"regular"},style:if h.level >= 3{"italic"}else{"normal"},[#if counter(heading).at(h.location()).first()>0{hnum(..counter(heading).at(h.location()))} #h.body]))
        })
      }
    }
    s("body")
  }
  if has("bibliography") or has("bib_manual"){
    front([KAYNAKÇA])
    if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:1cm)}else{s("bib_manual")}
  }
  if has("appendix"){
    front([EKLER])
    counter(heading).update(0)
    set par(leading:1.8pt,spacing:1.8pt)
    set heading(numbering:"Ek 1.")
    show heading.where(level:1):h=>{
      let n=counter(heading).at(h.location()).first()
      if n>1{next()}
      block(width:100%,above:lead,below:lead,sticky:true,cl([#numbering("Ek 1.",n) #h.body],bold:true))
    }
    show heading.where(level:2):set heading(numbering:none,outlined:false)
    s("appendix")
  }
  if named and not phd and has("cv"){block(width:100%,above:6pt,below:6pt,[Öz geçmiş sayfası doktora tezi biçiminde yer alır. Uygunsa doktora derecesini seçin.])}
  if named and phd and has("cv"){
    front([ÖZGEÇMİŞ])
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    table(columns:(45mm,1fr),stroke:.5pt,inset:4pt,align:left+top,[Adı-Soyadı],names,[Bildiği Yabancı Diller],g("cv_languages"),[Eğitim Durumu],g("cv_education"),[Çalıştığı Kurum],g("cv_experience"),[Üye Olduğu Bilimsel ve Meslekî Kuruluşlar],g("cv_memberships"),[Katıldığı Proje ve Toplantılar],g("cv_projects"),[Yayınlar],s("cv"))
  }
}
