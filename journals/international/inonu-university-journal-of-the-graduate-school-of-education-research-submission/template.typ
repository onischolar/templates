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
  let titlepage=g("export_mode",d:"main")=="title-page"
  let branch(k)=if named{s(k)}else{s(k+"-blind")}
  let combine(a,b)=if has(a) and has(b){a;parbreak();b}else if has(a){a}else{b}
  let aff(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let primary=if contacts.len()>0{contacts}else if authors.len()>0{(authors.first(),)}else{()}
  let serif=("Minion Pro",)+latin-serif
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"a4",margin:(left:20mm,right:17.5mm,top:34mm,bottom:24mm),numbering:none)
  set text(font:serif,size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:5.3pt,spacing:8.3pt,first-line-indent:(amount:6mm,all:true))
  let headingcase(h)=if h.body.has("text"){upper(h.body.text)}else{h.body}
  set heading(numbering:none)
  show heading:set text(size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:15.3pt,below:5.3pt)
  show heading.where(level:1):h=>block(width:100%,sticky:true,align(left,headingcase(h)))
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:10pt,weight:"regular",style:"italic")
  let field(t,c)=if has(c){heading(numbering:none,t);c;parbreak()}
  let title(t)=if has(t){
    block(width:100%,sticky:true,above:8pt,below:12pt,{
      set par(justify:false,first-line-indent:0pt,leading:2.55pt,spacing:2.55pt)
      align(left,text(size:17pt,weight:"bold",t))
    })
  }
  let authorinfo()=if named{
    block(width:100%,below:10pt,{
      set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:5pt)
      for a in authors {
        [#strong(a.name)#if aff(a).len()>0{[, #aff(a).join("; ")]}#if has(a.at("email",default:"")){[, #a.email]}#if a in primary{[ (Corresponding Author)]}]
        if has(a.at("orcid",default:"")){[ ORCID: #a.orcid]}
        parbreak()
      }
      s("correspondence");s("author-note")
    })
  }
  let en=if tr{s("abstract-en")}else{combine(s("abstract"),s("abstract-en"))}
  let tu=if tr{combine(s("abstract"),s("abstract-tr"))}else{s("abstract-tr")}
  let en-title=if tr{g("title_en")}else{meta.title}
  let tu-title=if tr{meta.title}else{g("title_tr")}
  let en-keys=if tr{meta.keywords_en_list}else{meta.keywords_list}
  let tu-keys=if tr{meta.keywords_list}else{g("keywords_tr").split(",").filter(has)}
  let subabs(k,t,lang)={
    let native=(lang=="tr")==tr
    let c=if native{combine(s("abstract-"+k),s("abstract-"+lang+"-"+k))}else{s("abstract-"+lang+"-"+k)}
    if has(c){block(width:100%,above:3pt,below:3pt,[#strong(t): #c])}
  }
  let hasstructured(lang)=("purpose","methods","results","implications").any(k=>has(s("abstract-"+lang+"-"+k)) or ((lang=="tr")==tr and has(s("abstract-"+k))))
  let abstractpart(c,keys,lang)=if has(c) or keys.len()>0 or hasstructured(lang){
    block(width:100%,above:8pt,below:10pt,{
      set text(size:10pt,lang:lang)
      set par(first-line-indent:0pt,leading:1.5pt,spacing:6pt,justify:true)
      align(left,strong(if lang=="tr"{[Özet]}else{[Abstract]}))
      if has(c){c;parbreak()}
      subabs("purpose",if lang=="tr"{[Amaç]}else{[Purpose]},lang)
      subabs("methods",if lang=="tr"{[Desen ve Yöntem]}else{[Design & Methodology]},lang)
      subabs("results",if lang=="tr"{[Bulgular]}else{[Findings]},lang)
      subabs("implications",if lang=="tr"{[Sonuçlar ve Öneriler]}else{[Implications & Suggestions]},lang)
      if keys.len()>0{
        block(width:100%,above:6pt,{
          align(left,strong(if lang=="tr"{[Anahtar Sözcükler:]}else{[Keywords:]}))
          for k in keys{k;parbreak()}
        })
      }
    })
  }
  let enpage=has(en-title) or has(en) or en-keys.len()>0 or hasstructured("en")
  let trpage=has(tu-title) or has(tu) or tu-keys.len()>0 or hasstructured("tr")
  if enpage{title(en-title);authorinfo();if not titlepage{abstractpart(en,en-keys,"en")}}
  if trpage{
    if enpage and not titlepage{pagebreak(weak:true)}
    title(tu-title);if not enpage{authorinfo()};if not titlepage{abstractpart(tu,tu-keys,"tr")}
  }
  if titlepage{return}
  let rest=("body","tables","figures","bibliography","bib_manual","appendix","extended-abstract","extended-abstract-en","extended-abstract-tr","notes","ethics-statement","ethics-statement-blind","consent","consent-blind","author-contributions","author-contributions-blind","competing-interests","competing-interests-blind","data-availability","data-availability-blind","ai-disclosure","ai-disclosure-blind","acknowledgements","funding").any(k=>has(s(k)))
  if rest{
    if enpage or trpage{pagebreak(weak:true)}
    set page(margin:(left:22mm,right:21mm,top:17mm,bottom:24mm),numbering:"1",number-align:bottom+center)
    set figure(numbering:"1",gap:6pt)
    show figure.where(kind:table):set figure(supplement:l([Tablo],[Table]))
    show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set text(size:10pt)
    show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
    show figure.caption:c=>context block(width:100%,sticky:true,below:6pt,align(left,{
      if c.kind==table{
        strong([#c.supplement #if c.numbering!=none{c.counter.display(c.numbering)}.])
        linebreak();emph(c.body)
      }else{emph([#c.supplement #if c.numbering!=none{c.counter.display(c.numbering)}.]);[ ];c.body}
    }))
    set table(align:left+top,inset:4pt)
    show table.cell:set text(size:10pt)
    show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    set math.equation(numbering:"(1)",number-align:right)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    s("body");s("tables");s("figures")
    field(l([Etik Kurul Onayı],[Ethics approval]),branch("ethics-statement"))
    field(l([Onam],[Consent]),branch("consent"))
    if named{field(l([Teşekkür],[Acknowledgements]),s("acknowledgements"));field(l([Finansman],[Funding]),s("funding"))}
    field(l([Yazar Katkısı],[Author contributions]),branch("author-contributions"))
    field(l([Çıkar Çatışması],[Conflict of interest]),branch("competing-interests"))
    field(l([Veri Erişilebilirliği],[Data availability]),branch("data-availability"))
    field(l([Yapay zekâ kullanımı],[AI disclosure]),branch("ai-disclosure"))
    field(l([Notlar],[Notes]),s("notes"))
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,l([Kaynakça],[References]))
      if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:.5in)}else{s("bib_manual")}
    }
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:l([Ek],[Appendix]))
      set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
      set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
      show heading.where(level:1):h=>{
        for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
        context block(width:100%,sticky:true,above:15.3pt,below:5.3pt,strong([#l([Ek],[Appendix]) #counter(heading).display("A") #h.body]))
      }
      s("appendix")
    }
    let native-ext=combine(s("extended-abstract"),if tr{s("extended-abstract-en")}else{s("extended-abstract-tr")})
    let other-ext=if tr{s("extended-abstract-tr")}else{s("extended-abstract-en")}
    if has(native-ext){pagebreak(weak:true);field(l([Extended Abstract],[Genişletilmiş Özet]),native-ext)}
    if has(other-ext){pagebreak(weak:true);field(l([Genişletilmiş Özet],[Extended Abstract]),other-ext)}
  }
}
