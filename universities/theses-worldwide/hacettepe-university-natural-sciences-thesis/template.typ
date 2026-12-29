#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let pair(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let tr=meta.lang.starts-with("tr")
  let l(a,b)=if tr{a}else{b}
  let named=not meta.is_blind
  let pv(k)=if named{g(k)}else{""}
  let a=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doctor=g("degree")=="doctor"
  let deg=if doctor{l([DOKTORA TEZİ],[Doctor of Philosophy])}else{l([YÜKSEK LİSANS TEZİ],[Master of Science])}
  let mode=g("export_mode",d:"complete")
  let paper=mode=="print"
  let new()=pagebreak(weak:true)
  let fresh()=if paper{pagebreak(to:"odd",weak:true)}else{new()}
  let up(x)=if tr{upper(x.replace("i","İ").replace("ı","I"))}else{upper(x)}
  let trtitle=if tr{meta.title}else{g("title_tr")}
  let entitle=if tr{g("title_en")}else{meta.title}
  let lead=8.7pt
  let single=1.8pt
  let f=if g("font_choice")=="arial"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif}
  let margin=(inside:30mm,outside:25mm,y:25mm)
  let face=if paper{margin}else{(left:30mm,right:25mm,y:25mm)}
  let foot(n)=context align(center,text(size:10pt,counter(page).display(n)))
  let content-present=has(a) or ("body","approval","ethics","copyright","abstract","abstract-tr","abstract-en","acknowledgements","symbols","abbreviations","bibliography","bib_manual","appendix","ethics-decision","publications","originality","cv","vita").any(k=>has(s(k)))
  set document(title:meta.title,author:if has(a){(a,)}else{()})
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"a4",margin:face,numbering:none)
  set text(font:f,size:12pt,top-edge:1em,bottom-edge:0pt,lang:l("tr","en"),hyphenate:false)
  set par(leading:lead,spacing:13.8pt,justify:true,first-line-indent:0pt)
  let front(t,listed:true)={
    show heading:set block(width:100%,sticky:true,above:0pt,below:27.6pt)
    show heading:set text(weight:"bold",size:14pt)
    show heading.where(level:1):h=>align(center,h.body)
    heading(numbering:none,outlined:listed,t)
  }
  let turk=if tr{pair(s("abstract"),s("abstract-tr"))}else{s("abstract-tr")}
  let english=if tr{s("abstract-en")}else{pair(s("abstract"),s("abstract-en"))}
  let tkeys=if tr{meta.keywords_list}else{g("keywords_tr").split(",").map(str.trim).filter(has)}
  let ekeys=if tr{meta.keywords_en_list}else{meta.keywords_list}
  let abstract(t,c,keys,is-tr)={
    front(if is-tr{[ÖZET]}else{[ABSTRACT]})
    set text(lang:if is-tr{"tr"}else{"en"})
    align(center,{
      set par(justify:false,leading:single,spacing:single)
      if has(t){text(size:14pt,weight:"bold",if is-tr{upper(t.replace("i","İ").replace("ı","I"))}else{upper(t)});v(20.7pt)}
      if has(a){strong(a);v(20.7pt)}
      if has(g("department")){[#if is-tr{if doctor{"Doktora"}else{"Yüksek Lisans"}}else{if doctor{"PhD"}else{"MSc"}}, #g("department")];parbreak()}
      if has(pv("advisor")){[#if is-tr{[Tez Danışmanı:]}else{[Supervisor:]} #pv("advisor")];parbreak()}
      if has(pv("coadvisor")){[#if is-tr{[Eş Danışman:]}else{[Co-supervisor:]} #pv("coadvisor")];parbreak()}
      let d=if is-tr{g("month_year")}else{g("month_year_en")}
      if has(d) or has(g("pages")){(d,if has(g("pages")){g("pages")+(if is-tr{" sayfa"}else{" pages"})}else{""}).filter(has).join(", ")}
    })
    v(20.7pt)
    c
    if keys.len()>0{parbreak();v(13.8pt);[#strong(if is-tr{[Anahtar Kelimeler:]}else{[Key Words:]}) #keys.join(", ")]}
  }
  if mode in ("abstract-tr","abstract-en"){
    if mode=="abstract-tr"{abstract(trtitle,turk,tkeys,true)}else{abstract(entitle,english,ekeys,false)}
    return
  }
  if paper and content-present{v(1pt);pagebreak();v(1pt);new()}
  align(center,{
    set par(justify:false,spacing:single,leading:single)
    v(20.7pt)
    text(weight:"bold",size:16pt,up(meta.title))
    if has(if tr{entitle}else{trtitle}){v(41.4pt);text(weight:"bold",size:16pt,if tr{upper(entitle)}else{upper(trtitle.replace("i","İ").replace("ı","I"))})}
    v(41.4pt)
    if has(a){strong(a)}
    if has(pv("advisor")){v(41.4pt);strong(pv("advisor"));parbreak();l([Tez Danışmanı],[Supervisor])}
    if has(pv("coadvisor")){v(18pt);strong(pv("coadvisor"));parbreak();l([Eş Danışman],[Co-supervisor])}
    v(1fr)
    if tr{
      [Hacettepe Üniversitesi \ Lisansüstü Eğitim-Öğretim ve Sınav Yönetmeliğinin]
      parbreak()
      if has(g("department")){[#g("department") Anabilim Dalı için Öngördüğü];parbreak()}
      [#deg olarak hazırlanmıştır.]
    }else{
      [Submitted to \ Graduate School of Science and Engineering of Hacettepe University \ as a Partial Fulfillment of the Requirements \ for the Award of the Degree of #deg]
      if has(g("department")){parbreak();[in #g("department")]}
    }
    v(27.6pt)
    g("year")
  })
  if not content-present{return}
  fresh()
  if named and (has(a) or has(s("approval")) or has(pv("advisor"))){
    [#l([ #a tarafından hazırlanan “#meta.title” başlıklı tez çalışması jüri tarafından #deg olarak kabul edilmiştir.],[This work titled “#meta.title” by #a has been approved for the degree of #deg by the examination committee.])]
    if has(s("approval")){parbreak();s("approval")}
    let jury=pv("jury").split(";").map(str.trim).filter(has)
    let member(n,r)=if has(n){
      grid(columns:(1fr,45mm),column-gutter:5mm,align:(left+top,right+bottom),block(height:17mm,{strong(n);linebreak();r}),block(height:17mm,align(bottom,line(length:44mm))))
    }
    v(13.8pt)
    if jury.len()>0{member(jury.first(),l([Başkan],[Head]))}
    member(pv("advisor"),l([Danışman],[Supervisor]))
    member(pv("coadvisor"),l([Eş Danışman],[Co-supervisor]))
    for j in jury.slice(calc.min(jury.len(),1)){member(j,l([Üye],[Member]))}
    v(15mm)
    l([Bu tez Hacettepe Üniversitesi Fen Bilimleri Enstitüsü tarafından #deg olarak onaylanmıştır.],[This thesis has been approved by the Graduate School of Science and Engineering of Hacettepe University.])
    v(15mm)
    align(right,[#pv("director") \ #l([Fen Bilimleri Enstitüsü Müdürü],[Director of the Institute])])
    fresh()
  }
  if named and has(s("dedication")){align(right+bottom,s("dedication"));fresh()}
  if named and (has(a) or has(s("ethics"))){
    front(l([ETİK],[ETHICS]),listed:false)
    if tr{[Hacettepe Üniversitesi Fen Bilimleri Enstitüsü tez yazım kurallarına uygun olarak hazırladığım bu tez çalışmasında,]
      parbreak();[tez içindeki bütün bilgi ve belgeleri akademik kurallar çerçevesinde elde ettiğimi,]
      parbreak();[görsel, işitsel ve yazılı tüm bilgi ve sonuçları bilimsel ahlak kurallarına uygun olarak sunduğumu,]
      parbreak();[başkalarının eserlerinden yararlanılması durumunda ilgili eserlere bilimsel normlara uygun olarak atıfta bulunduğumu,]
      parbreak();[atıfta bulunduğum eserlerin tümünü kaynak olarak gösterdiğimi,]
      parbreak();[kullanılan verilerde herhangi bir değişiklik yapmadığımı,]
      parbreak();[ve bu tezin herhangi bir bölümünü bu üniversite veya başka bir üniversitede başka bir tez çalışması olarak sunmadığımı]
      parbreak();[beyan ederim.]
    }else{[In this thesis study, prepared in accordance with the spelling rules of Institute of Graduate School of Science and Engineering of Hacettepe University, I declare that all the information and documents have been obtained in the base of the academic rules; all audio-visual and written information and results have been presented according to the rules of scientific ethics; citation to others’ works and scientific studies have been cited in accordance with scientific standards; all cited studies have been fully referenced; I did not do any distortion in the data set; and any part of this thesis has not been presented as another thesis study at this or any other university.]}
    if has(s("ethics")){parbreak();s("ethics")}
    v(20mm)
    align(right,[#pv("signing_date") \ #l([İmza],[Signature]) \ #a])
    fresh()
  }
  if named and (has(a) or has(s("copyright"))){
    front([YAYINLANMA VE FİKRİ MÜLKİYET HAKLARI BEYANI],listed:false)
    [Enstitü tarafından onaylanan lisansüstü tezimin/raporumun tamamını veya herhangi bir kısmını, basılı (kağıt) ve elektronik formatta arşivleme ve aşağıda verilen koşullarla kullanıma açma iznini Hacettepe üniversitesine verdiğimi bildiririm. Bu izinle Üniversiteye verilen kullanım hakları dışındaki tüm fikri mülkiyet haklarım bende kalacak, tezimin tamamının ya da bir bölümünün gelecekteki çalışmalarda (makale, kitap, lisans ve patent vb.) kullanım hakları bana ait olacaktır.]
    [Tezin kendi orijinal çalışmam olduğunu, başkalarının haklarını ihlal etmediğimi ve tezimin tek yetkili sahibi olduğumu beyan ve taahhüt ederim. Tezimde yer alan telif hakkı bulunan ve sahiplerinden yazılı izin alınarak kullanması zorunlu metinlerin yazılı izin alarak kullandığımı ve istenildiğinde suretlerini Üniversiteye teslim etmeyi taahhüt ederim.]
    [Yükseköğretim Kurulu tarafından yayınlanan “Lisansüstü Tezlerin Elektronik Ortamda Toplanması, Düzenlenmesi ve Erişime Açılmasına İlişkin Yönerge” kapsamında tezim aşağıda belirtilen koşullar haricince YÖK Ulusal Tez Merkezi / H. Ü. Kütüphaneleri Açık Erişim Sisteminde erişime açılır.]
    let chosen(k)=if g("access")==k{[☒]}else{[☐]}
    for (k,t) in (("two-years",[Enstitü / Fakülte yönetim kurulu kararı ile tezimin erişime açılması mezuniyet tarihimden itibaren 2 yıl ertelenmiştir.]),("months",[Enstitü / Fakülte yönetim kurulu gerekçeli kararı ile tezimin erişime açılması #g("embargo_months") ay ertelenmiştir.]),("confidential",[Tezim ile ilgili gizlilik kararı verilmiştir.])){parbreak();[#chosen(k) #t]}
    if has(s("copyright")){parbreak();s("copyright")}
    v(15mm)
    align(right,[#pv("signing_date") \ İmza \ #a])
    fresh()
  }
  counter(page).update(1)
  set page(numbering:"i",footer:foot("i"))
  if has(turk) or tkeys.len()>0{abstract(trtitle,turk,tkeys,true);new()}
  if has(english) or ekeys.len()>0{abstract(entitle,english,ekeys,false);new()}
  if named and has(s("acknowledgements")){front(l([TEŞEKKÜR],[ACKNOWLEDGEMENTS]));s("acknowledgements");new()}
  front(l([İÇİNDEKİLER],[TABLE OF CONTENTS]),listed:false)
  set par(leading:single,spacing:single)
  outline(title:none,depth:5,indent:6mm)
  new()
  context{
    for (t,k) in ((l([ÇİZELGELER],[TABLES]),table),(l([ŞEKİLLER],[FIGURES]),image)){
      if query(figure.where(kind:k)).any(f=>f.caption!=none){front(t);set par(leading:single,spacing:single);outline(title:none,target:figure.where(kind:k));new()}
    }
  }
  if has(s("symbols")) or has(s("abbreviations")){front(l([SİMGELER VE KISALTMALAR],[SYMBOLS AND ABBREVIATIONS]));s("symbols");parbreak();s("abbreviations");new()}
  fresh()
  counter(page).update(1)
  set page(numbering:"1",footer:foot("1"))
  set par(leading:lead,spacing:13.8pt,justify:true)
  counter(heading).update(0)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(leading:single,first-line-indent:0pt)
  show heading:set block(width:100%,sticky:true,above:17pt,below:6pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):h=>{
    fresh()
    if h.numbering!=none{
      for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
      align(center,if tr{show regex("[iı]"):x=>up(x.text);show text:upper;h}else{show text:upper;h})
    }else{align(center,h)}
  }
  show heading.where(level:1):set block(above:6pt,below:12pt)
  set figure(numbering:n=>numbering("1.1",calc.max(1,counter(heading).get().first()),n),gap:20.7pt)
  show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
  show figure.where(kind:table):set figure(supplement:l([Çizelge],[Table]))
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set par(leading:single,justify:true,first-line-indent:0pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  show table.cell:set par(leading:single,spacing:single,first-line-indent:0pt)
  set table(align:left+top,inset:4pt)
  set math.equation(numbering:n=>[(#numbering("1.1",calc.max(1,counter(heading).get().first()),n))],number-align:right)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt)
  s("body")
  if has(s("bibliography")) or has(s("bib_manual")){
    fresh()
    front(l([KAYNAKLAR],[REFERENCES]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:3.87pt,entry-spacing:6pt)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    fresh()
    front(l([EKLER],[APPENDICES]))
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:l([Ek],[Appendix]))
    set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
    show heading.where(level:1):h=>{
      for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
      block(width:100%,sticky:true,above:13.8pt,below:lead,strong([#l([Ek],[Appendix]) #context counter(heading).display(h.numbering) #h.body]))
    }
    s("appendix")
  }
  for (t,k) in ((l([ETİK KURUL İZNİ],[ETHICS BOARD APPROVAL]),"ethics-decision"),(l([TEZDEN TÜRETİLEN YAYINLAR],[PUBLICATIONS ARISING FROM THE THESIS]),"publications"),(l([ORİJİNALLİK RAPORU],[ORIGINALITY REPORT]),"originality")){
    if named and has(s(k)){fresh();front(t);s(k)}
  }
  if named and (has(s("cv")) or has(s("vita"))){fresh();front(l([ÖZGEÇMİŞ],[CURRICULUM VITAE]));pair(s("cv"),s("vita"))}
  if paper{new();set page(numbering:none,footer:none);v(1pt)}
}
