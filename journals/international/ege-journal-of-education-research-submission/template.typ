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
  let star=if has(s("author-note")){"**"}else{"*"}
  let title-en=if tr{g("title_en")}else{meta.title}
  let title-tr=if tr{meta.title}else{g("title_tr")}
  let en=if tr{s("abstract-en")}else{combine(s("abstract"),s("abstract-en"))}
  let tu=if tr{combine(s("abstract"),s("abstract-tr"))}else{s("abstract-tr")}
  let en-keys=if tr{meta.keywords_en_list}else{meta.keywords_list}
  let tu-keys=if tr{meta.keywords_list}else{g("keywords_tr").split(",").filter(has)}
  let ext-en=if tr{combine(s("extended-abstract"),s("extended-abstract-en"))}else{s("extended-abstract-en")}
  let ext-tr=if tr{s("extended-abstract-tr")}else{combine(s("extended-abstract"),s("extended-abstract-tr"))}
  set document(title:meta.title,author:authors.map(a=>a.name))
  show: oni-academic-defaults.with(table-align:left)
  show: oni-figures.with(layout:p=>{
    let caps={p.words;p.captions}
    if p.above{caps;p.body}else{p.body;caps}
    if p.note!=none{
      block(width:100%,above:3pt,below:12pt,{
        set align(left)
        show align:it=>it.body
        align(left,text(size:8pt,p.note))
      })
    }
    p.footnotes
  })
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,top-edge:1em,bottom-edge:0pt,size:10pt)
  set par(justify:true,leading:1.5pt,spacing:7.5pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold",fill:rgb("#2a2a65"))
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:5)).or(heading.where(level:6)):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:5)).or(heading.where(level:6)):set block(width:100%,sticky:true,above:12pt,below:6pt)
  show heading.where(level:2):set text(size:10pt)
  show heading.where(level:3):it=>[#text(size:10pt,weight:"bold",style:"italic")[#it.body.] #h(.2em)]
  show heading.where(level:4):it=>[#text(size:10pt,weight:"regular",style:"italic")[#it.body.] #h(.2em)]
  show heading.where(level:5).or(heading.where(level:6)):set text(size:10pt,style:"italic",weight:"regular")
  let field(t,c)=if has(c){heading(numbering:none,t);c;parbreak()}
  let title(t,lang)=if has(t){block(width:100%,above:12pt,below:12pt,sticky:true,{
    set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
    align(left,text(weight:"bold",fill:rgb("#2a2a65"),size:if lang=="tr"{11pt}else{11pt},lang:lang,t))
  })}
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  let authorline()=if named and authors.len()>0{
    block(width:100%,below:6pt,text(size:10pt,{
      for (i,a) in authors.enumerate(){
        if i>0{[, ]}
        a.name
        if a in contacts{
          if a==contacts.first(){
            footnote(numbering:n=>star,[
              #l([Sorumlu Yazar / Corresponding Author],[Corresponding Author / Sorumlu Yazar])
              #if has(s("correspondence")){[ — #s("correspondence")]}
            ])
          }else{super(star)}
        }
        let details=aff(a)
        if has(a.at("email",default:"")){details.push(a.email)}
        let orcid=a.at("orcid",default:"")
        if has(orcid){details.push("ORCID: "+orcid)}
        footnote(numbering:n=>str(i+1),if details.len()>0{details.join(", ")}else{a.name})
      }
      if contacts.len()==0 and has(s("correspondence")){
        footnote(numbering:n=>star,s("correspondence"))
      }
    }))
  }
  let article-kind(lang)=if g("article_type",d:"research")=="review"{if lang=="tr"{[Derleme]}else{[Review Article]}}else{if lang=="tr"{[Araştırma Makalesi]}else{[Research Article]}}
  let abstractpart(c,keys,lang)=if has(c) or keys.len()>0{
    block(width:100%,above:6pt,below:6pt,{
      set text(size:8pt,lang:lang)
      set par(first-line-indent:0pt,leading:1.2pt,spacing:4pt,justify:true)
      grid(columns:(3.3fr,1fr),gutter:8mm,
        {text(fill:rgb("#2a2a65"),weight:"bold",if lang=="tr"{[Öz]}else{[Abstract]});parbreak();if has(c){c}},
        align(right,{
          set par(justify:false)
          if keys.len()>0{
            text(fill:rgb("#e75521"),weight:"bold",if lang=="tr"{[Anahtar Sözcükler]}else{[Keywords]})
            parbreak()
            for k in keys{k;parbreak()}
          }
          text(fill:rgb("#e75521"),weight:"bold",if lang=="tr"{[Makale Hakkında]}else{[Article Info]})
          parbreak()
          article-kind(lang)
        })
      )
    })
  }
  let frontlang=if tr{"tr"}else{"en"}
  align(left,grid(columns:(1fr,1fr),gutter:8mm,
    block(fill:rgb("#e75521"),width:100%,inset:2pt,text(fill:white,size:9pt,[ISSN: 1307-4474])),
    block(fill:rgb("#2a2a65"),width:100%,inset:2pt,align(right,text(fill:white,size:9pt,[Ege Journal of Education])))
  ))
  let first-title=if tr{title-tr}else{title-en}
  let second-title=if tr{title-en}else{title-tr}
  if named and has(s("author-note")){
    title([#first-title#footnote(numbering:n=>"*",s("author-note"))],frontlang)
  }else{title(first-title,frontlang)}
  authorline()
  if named and authors.len()==0 and has(s("correspondence")){
    footnote(numbering:n=>star,s("correspondence"))
  }
  line(length:100%,stroke:.4pt+rgb("#e75521"))
  if mode!="title-page"{
    if tr{abstractpart(tu,tu-keys,"tr")}else{abstractpart(en,en-keys,"en")}
  }
  if has(second-title){title(second-title,if tr{"en"}else{"tr"});line(length:100%,stroke:.4pt+rgb("#e75521"))}
  if mode!="title-page"{
    if tr{abstractpart(en,en-keys,"en")}else{abstractpart(tu,tu-keys,"tr")}
  }
  if mode=="title-page"{return}
  if has(ext-en){pagebreak(weak:true);field([Extended Summary],ext-en)}
  if has(ext-tr){pagebreak(weak:true);field([Genişletilmiş Türkçe Özet],ext-tr)}
  let rest=("body","tables","figures","bibliography","bib_manual","appendix","acknowledgements","funding","ethics-statement","ethics-statement-blind","competing-interests","competing-interests-blind","author-contributions","author-contributions-blind","data-availability","data-availability-blind","ai-disclosure","ai-disclosure-blind","notes").any(k=>has(s(k)))
  if rest{
    pagebreak(weak:true)
    counter(footnote).update(0)
    set figure(numbering:"1",gap:6pt)
    show figure.where(kind:table):set figure(supplement:l([Tablo],[Table]))
    show figure.where(kind:image):set figure(supplement:l([Şekil],[Figure]))
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set text(size:9pt)
    show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
    show figure.caption:c=>context block(width:100%,sticky:true,above:6pt,below:6pt,align(left,{
      if c.kind==table{
        [#c.supplement #if c.numbering!=none{c.counter.display(c.numbering)}]
        linebreak();emph(c.body)
      }else{emph([#c.supplement #if c.numbering!=none{c.counter.display(c.numbering)}.]);[ ];c.body}
    }))
    set table(align:left+top,inset:4pt)
    show table.cell:set text(size:9pt)
    show table.cell:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
    set math.equation(numbering:"(1)",number-align:right)
    show footnote.entry:set text(size:8pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    if has(s("body")){oni-run-in-headings(s("body"),levels:(3,4))}
    s("tables");s("figures")
    if named{field(l([Teşekkür],[Acknowledgements]),s("acknowledgements"));field(l([Finansman],[Funding]),s("funding"))}
    field(l([Etik Kurul Onayı],[Ethics Committee Permission]),branch("ethics-statement"))
    field(l([Çıkar Çatışması Beyanı],[Declaration of Competing Interest]),branch("competing-interests"))
    field(l([Yazar Katkısı],[Author Contributions]),branch("author-contributions"))
    field(l([Veri Kullanılabilirliği Beyanı],[Data Availability]),branch("data-availability"))
    field(l([Yapay Zekâ Kullanımı],[AI Use]),branch("ai-disclosure"))
    field(l([Notlar],[Notes]),s("notes"))
    if has(s("bibliography")) or has(s("bib_manual")){
      pagebreak(weak:true)
      heading(numbering:none,l([Kaynakça],[References]))
      if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:7.5pt,hanging-indent:7.5mm)}else{s("bib_manual")}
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
      oni-run-in-headings(s("appendix"),levels:(3,4))
    }
  }
  
  if rest{block(width:100%,above:12pt,grid(columns:(1fr,1fr),gutter:0pt,rect(width:100%,height:2pt,fill:rgb("#e75521"),stroke:none),rect(width:100%,height:2pt,fill:rgb("#2a2a65"),stroke:none)))}
}
