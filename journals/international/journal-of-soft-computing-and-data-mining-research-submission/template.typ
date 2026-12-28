#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let ms=meta.lang_code=="ms"
  let l(m,e)=if ms{m}else{e}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let priv(k)=if named{g(k)}else{""}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let navy=rgb("#2f5496")
  let journal=[Journal of Soft Computing and Data Mining]
  let short=[J. of Soft Computing and Data Mining]
  let font=("Cambria",)+latin-serif
  let pinfo=priv("publication_info")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:font,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:if ms{"ms"}else{"en"},region:if ms{"MY"}else{"GB"},hyphenate:false)
  set page(paper:"a4",margin:(left:20.32mm,right:20.32mm,top:26.67mm,bottom:20.32mm),header-ascent:24.8pt,numbering:none,
    header:context {
      let n=here().page()
      if n==1{
        align(right,text(size:18pt,top-edge:18pt,weight:"bold",[JSCDM]))
      }else{
        let folio=text(size:12pt,top-edge:12pt,str(n))
        let j=text(size:8pt,top-edge:8pt,[#short #pinfo])
        if calc.even(n){grid(columns:(1fr,auto),align:(left,right),j,folio)}else{grid(columns:(auto,1fr),align:(left,right),folio,j)}
      }
    },
    footer:context if here().page()==1 and has(priv("license_statement")){text(size:9pt,top-edge:9pt,priv("license_statement"))})
  set par(first-line-indent:(amount:18pt,all:false),leading:1.7pt,spacing:1.7pt,justify:true)
  place(top+left,dx:-57.6pt,dy:-12pt,rect(width:154pt,height:99pt,fill:rgb("#b2c4e1"),stroke:none,radius:(top-right:16pt,bottom-right:16pt)))
  place(top+left,dx:-51pt,dy:18pt,image("publisher-logo.png",width:137pt,alt:"UTHM Penerbit, Universiti Tun Hussein Onn Malaysia"))
  block(width:100%,height:86pt,{
    set par(first-line-indent:0pt,leading:1.9pt,spacing:1.9pt,justify:false)
    pad(left:98pt,{
      line(length:100%,stroke:.5pt)
      v(6pt)
      text(size:11pt,top-edge:11pt,weight:"bold",upper(journal))
      parbreak()
      text(size:11pt,top-edge:11pt,[e-ISSN: 2716-621X])
      if has(pinfo){parbreak();v(6pt);text(size:9pt,top-edge:9pt,pinfo)}
      parbreak()
      text(size:9pt,top-edge:9pt,link("https://journal.uthm.edu.my/index.php/jscdm",[https://journal.uthm.edu.my/index.php/jscdm]))
      v(5pt)
      line(length:100%,stroke:.5pt)
    })
  })
  block(width:100%,sticky:true,above:12pt,below:12pt,{
    set par(first-line-indent:0pt,justify:false)
    text(size:18pt,top-edge:18pt,weight:"bold",fill:navy,meta.title)
  })
  if ms and has(g("title_en")) and g("title_en")!=meta.title{
    block(width:100%,sticky:true,below:12pt,{
      set par(first-line-indent:0pt,justify:false)
      text(size:18pt,top-edge:18pt,weight:"bold",fill:navy,lang:"en",g("title_en"))
    })
  }
  if authors.len()>0{
    block(width:100%,below:10pt,{
      set par(first-line-indent:0pt,justify:false)
      text(size:14pt,top-edge:14pt,weight:"bold",authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join(", "))
    })
    for (i,u) in orgs.enumerate(){
      block(width:100%,below:2pt,{
        set par(first-line-indent:0pt,justify:false)
        pad(left:7pt,grid(columns:(12pt,1fr),gutter:2pt,align:left+top,text(size:8pt,super(str(i+1))),emph(u)))
      })
    }
  }
  let eq=if named and has(g("corresponding_email")){g("corresponding_email")}else if named{authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).join("; ")}else{""}
  if has(eq){block(width:100%,above:9pt,[\*Corresponding Author: #eq])}
  if has(priv("article_doi")){block(width:100%,[DOI: #priv("article_doi")])}
  let dates=((l("Diserah","Received"),"received"),(l("Diterima","Accepted"),"accepted"),(l("Diterbitkan","Available online"),"published")).filter(x=>has(priv(x.at(1))))
  let words=meta.keywords_list.join(", ")
  let explicit=s(if ms{"abstract-ms"}else{"abstract-en"})
  let other=s(if ms{"abstract-en"}else{"abstract-ms"})
  let abstract=if has(s("abstract")) and has(explicit) and explicit!=s("abstract"){s("abstract")+parbreak()+explicit}else if has(s("abstract")){s("abstract")}else{explicit}
  let label(t)=text(weight:"bold",fill:navy,t)
  if has(abstract) or has(other) or has(words) or has(g("keywords_other")) or dates.len()>0{
    block(width:100%,above:8pt,below:10pt,{
      set par(first-line-indent:0pt,leading:1.7pt,spacing:1.7pt,justify:false)
      line(length:100%,stroke:.5pt)
      grid(columns:(60.64mm,1fr),gutter:0pt,align:left+top,inset:5.4pt,
        {
          if dates.len()>0{label(l([Maklumat Artikel],[Article Info]));parbreak();v(4pt);for (t,k) in dates{[#t: #priv(k)];parbreak()}}
          if has(words){if dates.len()>0{v(8pt)};label(l([Kata Kunci],[Keywords]));parbreak();v(4pt);words}
          if has(g("keywords_other")){v(6pt);label(l([Keywords],[Kata Kunci]));parbreak();g("keywords_other")}
        },
        {
          if has(abstract){label(l([Abstrak],[Abstract]));parbreak();v(4pt);set par(justify:true);abstract}
          if has(other){parbreak();v(6pt);label(l([Abstract],[Abstrak]));parbreak();v(4pt);set par(justify:true);other}
        })
      line(length:100%,stroke:.5pt)
    })
  }
  let hnum(..n)=if n.pos().len()==1{str(n.pos().first())+"."}else{n.pos().map(str).join(".")}
  set heading(numbering:hnum)
  show heading:it=>context{
    set par(first-line-indent:0pt,justify:false)
    let level=it.level
    let size=if level<=3{12pt}else{10pt}
    let prefix=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location())) #h(4pt)]}
    block(width:100%,sticky:true,above:12pt,below:4pt,pad(left:calc.min(level - 1,3)*18pt,
      text(size:size,top-edge:size,fill:navy,weight:"bold",style:if level>3{"italic"}else{"normal"},prefix+it.body)))
  }
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:8pt,below:18pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set text(size:10pt,top-edge:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.7pt,spacing:1.7pt)
  show figure.caption:it=>context block(width:100%,sticky:it.kind==table,align(center,[#if it.numbering!=none{strong([#it.supplement #it.counter.display(it.numbering)]);h(.4em)}#it.body]))
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.7pt,spacing:1.7pt)
  set math.equation(numbering:"(1)")
  set footnote(numbering:"a")
  show footnote.entry:set text(size:7pt,top-edge:7pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt)
  let sub(t)=heading(numbering:none,t)
  let combine(x,y)=if has(x) and has(y) and x!=y{x+parbreak()+y}else if has(x){x}else{y}
  let section(t,x,required:false)=if has(x) or required{sub(t);if has(x){x}else{l([Tidak diberikan.],[Not provided.])};parbreak()}
  s("body");s("figures");s("tables")
  let full=has(s("body"))
  if named{
    section([Acknowledgement],combine(s("acknowledgements"),s("funding")),required:full)
    section([Data Available Statement],s("data-availability"),required:full and not ms)
    section([Conflict of Interest],combine(s("conflicts-of-interest"),g("conflict_statement")),required:full)
    section([Author Contribution],combine(s("author-contributions"),g("contribution_statement")),required:full)
    section([Ethics Approval],s("ethics"))
    section([Declaration of AI Use in Manuscript Preparation],s("ai-disclosure"))
  }else{
    section([Data Available Statement],g("blind_data_statement"),required:full and not ms)
    section([Conflict of Interest],g("blind_conflict_statement"),required:full)
    section([Author Contribution],g("blind_contribution_statement"),required:full)
    section([Ethics Approval],g("blind_ethics_statement"))
    section([Declaration of AI Use in Manuscript Preparation],g("blind_ai_statement"))
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):it=>context block(width:100%,sticky:true,above:12pt,below:4pt,{
      set par(first-line-indent:0pt,justify:false)
      text(size:12pt,top-edge:12pt,fill:navy,weight:"bold",[Appendix #numbering(it.numbering,..counter(heading).at(it.location())): #it.body])
    })
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    let reset()={counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)}
    for el in s("appendix").at("children",default:(s("appendix"),)){
      if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{reset()}
      el
    }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    sub([References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.7pt,entry-spacing:1.7pt,hanging-indent:18pt)}else{
      set par(first-line-indent:0pt,hanging-indent:18pt)
      s("bib_manual")
    }
  }
}
