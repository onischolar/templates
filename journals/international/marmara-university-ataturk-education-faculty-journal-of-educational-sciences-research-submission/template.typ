#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let tr=meta.lang_code=="tr"
  let l(t,e)=if tr{t}else{e}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("export_mode",d:"complete")
  let branch(k)=if named{s(k)}else{s(k+"-blind")}
  let combine(a,b)=if has(a) and has(b){a;parbreak();b}else if has(a){a}else{b}
  let aff(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let primary=if contacts.len()>0{contacts}else if authors.len()>0{(authors.first(),)}else{()}
  let title-en=if tr{g("title_en")}else{meta.title}
  let title-tr=if tr{meta.title}else{g("title_tr")}
  let en=if tr{s("abstract-en")}else{combine(s("abstract"),s("abstract-en"))}
  let tu=if tr{combine(s("abstract"),s("abstract-tr"))}else{s("abstract-tr")}
  let en-keys=if tr{meta.keywords_en_list}else{meta.keywords_list}
  let tu-keys=if tr{meta.keywords_list}else{g("keywords_tr").split(",").filter(has)}
  let ext-en=if tr{combine(s("extended-abstract"),s("extended-abstract-en"))}else{s("extended-abstract-en")}
  let ext-tr=if tr{s("extended-abstract-tr")}else{combine(s("extended-abstract"),s("extended-abstract-tr"))}
  set document(title:meta.title,author:authors.map(a=>a.name))
  show: oni-academic-defaults
  show: oni-figures
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,top-edge:1em,bottom-edge:0pt,size:12pt)
  set par(justify:true,leading:8.7pt,spacing:14.7pt,first-line-indent:(amount:12.5mm,all:true))
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",fill:black)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:12pt,below:6pt)
  show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,if h.body.has("text"){if tr{upper(h.body.text.replace("i","İ").replace("ı","I"))}else{upper(h.body.text)}}else{h.body}))
  show heading.where(level:3):set text(size:10pt,style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:10pt,style:"italic")
  let field(t,c)=if has(c){heading(numbering:none,t);c;parbreak()}
  let title(t,lang)=if has(t){block(width:100%,above:12pt,below:12pt,sticky:true,{
    set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
    align(center,text(weight:"bold",fill:black,size:if lang=="tr"{14pt}else{12pt},lang:lang,t))
  })}
  let authorinfo()=if named{block(width:100%,above:6pt,below:10pt,{
    set text(size:10pt)
    set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:5pt)
    for (i,a) in authors.enumerate(){
      [#(i+1)]
      if aff(a).len()>0{[, #aff(a).join("; ")]}
      if has(a.at("email",default:"")){[, #a.email]}
      if has(a.at("orcid",default:"")){[ ORCID: #a.orcid]}
      if a in primary{l([ (Sorumlu Yazar)],[ (Corresponding Author)])}
      parbreak()
    }
    s("correspondence");s("author-note")
  })}
  let abstractpart(c,keys,lang)=if has(c) or keys.len()>0{
    block(width:100%,above:8pt,below:10pt,{
      set text(size:10pt,lang:lang)
      set par(first-line-indent:0pt,leading:1.5pt,spacing:6pt,justify:true)
      strong(if lang=="tr"{[Öz]}else{[Abstract]})
      parbreak()
      if has(c){c;parbreak()}
      if keys.len()>0{block(width:100%,above:11.5pt,[#strong(if lang=="tr"{[Anahtar Kelimeler:]}else{[Keywords:]}) #keys.join(", ")])}
    })
  }
  if mode=="title-page"{
    align(center,strong([BAŞLIK SAYFASI / TITLE PAGE]))
    field([Makalenin Türkçe Adı / Turkish Title of the Manuscript],title-tr)
    field([Makalenin İngilizce Adı / English Title of the Manuscript],title-en)
    if named{
      align(left,strong([YAZAR BİLGİLERİ / AUTHOR INFORMATION]))
      for (i,a) in authors.enumerate(){
        block(width:100%,above:10pt,below:10pt,{
          set text(size:10pt)
          set par(first-line-indent:0pt,justify:false)
          table(columns:(1fr,1.2fr),align:left+top,inset:5pt,stroke:.5pt,
            [Yazar Sırası / Author Order],str(i+1),
            [Adı Soyadı / Full Name],a.name,
            [ORCID],a.at("orcid",default:""),
            [E-posta Adresi / E-mail Address],a.at("email",default:""),
            [Kurum Bilgisi / Affiliation],aff(a).join("; ")
          )
        })
      }
      field([Yazar Bilgileri / Author Information],g("author_details"))
      s("correspondence");s("author-note")
    }
  }else{
    align(center,text(size:9pt,weight:"bold",if tr{if g("article_type")=="review"{[DERLEME]}else{[ARAŞTIRMA MAKALESİ]}}else{if g("article_type")=="review"{[REVIEW ARTICLE]}else{[RESEARCH ARTICLE]}}))
    title(title-tr,"tr");title(title-en,"en")
    if named and authors.len()>0{
      block(width:100%,above:8pt,below:12pt,align(right,{
        set par(first-line-indent:0pt)
        for (i,a) in authors.enumerate(){[#strong(a.name)#super(str(i+1))];parbreak()}
      }))
    }
  }
  if mode=="title-page" or mode=="complete"{
    if named{
      field(l([Tez Bilgisi],[Thesis Information]),s("thesis-information"))
      field(l([Finansman],[Funding]),s("funding"))
      field(l([Etik Kurul Onayı],[Ethics Committee Approval]),s("ethics-statement"))
      field(l([Yazar Katkısı],[Author Contributions]),s("author-contributions"))
      field(l([Çıkar Çatışması],[Conflict of Interest]),s("competing-interests"))
    }
  }
  if mode=="title-page"{return}
  abstractpart(tu,tu-keys,"tr");abstractpart(en,en-keys,"en")
  if named{
    authorinfo()
    field([Yazar Bilgileri / Author Information],g("author_details"))
  }
  if mode=="title-page"{return}
  
  let rest=("body","tables","figures","bibliography","bib_manual","appendix","acknowledgements","funding","ethics-statement","ethics-statement-blind","competing-interests","competing-interests-blind","author-contributions","author-contributions-blind","data-availability","data-availability-blind","ai-disclosure","ai-disclosure-blind","notes").any(k=>has(s(k)))
  if rest{
    
    set figure(numbering:"1",gap:6pt)
    show figure.where(kind:table):set figure(supplement:l([Tablo],[Table]))
    show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:top)
    show figure.caption:set text(size:12pt)
    show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
    show figure.caption:c=>context block(width:100%,sticky:true,above:6pt,below:6pt,align(left,{
      strong([#c.supplement #if c.numbering!=none{c.counter.display(c.numbering)}.])
      linebreak();emph(c.body)
    }))
    set table(align:left+top,inset:4pt)
    show table.cell:set text(size:12pt)
    show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    set math.equation(numbering:"(1)",number-align:right)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    s("body")
    s("tables");s("figures")
    if named{field(l([Teşekkür],[Acknowledgements]),s("acknowledgements"));if mode=="main"{field(l([Finansman],[Funding]),s("funding"));field(l([Tez Bilgisi],[Thesis Information]),s("thesis-information"))}}
    if not named or mode=="main"{field(l([Etik Kurul Onayı],[Ethics Committee Permission]),branch("ethics-statement"))
    field(l([Çıkar Çatışması Beyanı],[Declaration of Competing Interest]),branch("competing-interests"))
    field(l([Yazar Katkısı],[Author Contributions]),branch("author-contributions"))
    }
    field(l([Veri Kullanılabilirliği Beyanı],[Data Availability]),branch("data-availability"))
    field(l([Yapay Zekâ Kullanımı],[AI Use]),branch("ai-disclosure"))
    field(l([Notlar],[Notes]),s("notes"))
    if has(s("bibliography")) or has(s("bib_manual")){
      
      heading(numbering:none,l([Kaynakça],[References]))
      if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:.5in)}else{s("bib_manual")}
    }
    if has(s("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:l([Ek],[Appendix]))
      set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
      set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
      show heading.where(level:1):h=>{
        pagebreak(weak:true)
        for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
        context block(width:100%,sticky:true,above:12pt,below:6pt,align(center,strong([#l([Ek],[Appendix]) #counter(heading).display("A") #h.body])))
      }
      s("appendix")
    }
  }
  if has(ext-en){pagebreak(weak:true);field([Extended Summary],ext-en)}
  if has(ext-tr){pagebreak(weak:true);field([Genişletilmiş Türkçe Özet],ext-tr)}
}
