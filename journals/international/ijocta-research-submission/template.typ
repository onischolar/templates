#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.5pt,spacing:3pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:9pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set block(above:12pt,below:6pt)
  show heading.where(level:3):set text(size:9.5pt)
  show heading.where(level:4):set text(size:9.5pt,weight:"regular",style:"italic")
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:9.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left,inset:3pt,stroke:.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show:oni-figures
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:10pt,sticky:true,text(size:14pt,top-edge:14pt,weight:"bold",t))}
  let rule()=line(length:100%,stroke:.45pt)
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let units=people.map(aff).flatten().dedup()
  let mark(a)=aff(a).map(u=>str(units.position(v=>v==u)+1)).join(",")
  let ident()=if named{
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:3pt)
    if people.len()>0{
      block(width:100%,below:6pt,text(size:11pt,people.map(a=>[#a.name#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])))
    }
    for (i,u) in units.enumerate(){block(width:100%,text(size:9pt,style:"italic")[#super(str(i+1)) #u])}
    for a in people{
      let details=(a.at("email",default:""),a.at("orcid",default:""),a.at("address",default:"")).filter(has)
      if details.len()>0 or a.at("corresponding",default:false){
        block(text(size:9pt,[#if a.at("corresponding",default:false){[*Corresponding author:* ]}#a.name#if details.len()>0{[; #details.join("; ")]}]))
      }
      if has(a.at("present_address",default:"")){block(text(size:9pt,[Present address (#a.name): #a.present_address]))}
    }
    if has(g("equal_contributors")){block(text(size:9pt,[These authors contributed equally to this work: #g("equal_contributors")]))}
    if present("contact-details"){block(text(size:9pt,s("contact-details")))}
  }
  let head()={
    set par(first-line-indent:0pt,justify:false)
    align(center,text(size:9pt,[An International Journal of Optimization and Control: Theories & Applications\
      ISSN: 2146-0957; eISSN: 2146-5703]))
    v(15pt)
    if has(g("article_type")){block(emph(g("article_type")))}
    title()
    ident()
    if present("abstract") or meta.keywords_list.len()>0 or has(g("msc_codes")){
      v(6pt);rule()
      grid(columns:(.33fr,.67fr),column-gutter:5mm,
        {set text(size:9pt);set par(justify:false,first-line-indent:0pt,leading:1.5pt)
          [ARTICLE INFO];rule()
          if meta.keywords_list.len()>0{[Keywords:];for k in meta.keywords_list{linebreak();emph(k)}}
          if has(g("msc_codes")){rule();[AMS Classification:];linebreak();g("msc_codes")}},
        {set text(size:9pt,top-edge:9pt);set par(justify:true,first-line-indent:0pt,leading:1.5pt)
          [ABSTRACT];rule();s("abstract")})
      rule()
    }
  }
  let statement(t,k,safe:"",confirmed:false,otherwise:[])={
    heading(numbering:none,t)
    let value=if named and present(k){s(k)}else{s(safe)}
    if has(value){value;parbreak()}
    else if confirmed{otherwise;parbreak()}
  }
  let statements()={
    if named{section("Acknowledgments","acknowledgements")}
    statement("Funding","funding",safe:"funding-blind",confirmed:g("funding_none",d:false),otherwise:[None.])
    statement("Conflict of interest","conflicts",safe:"conflicts-blind",confirmed:g("conflicts_none",d:false),otherwise:[The authors declare no conflicts of interest.])
    heading(numbering:none)[Author contributions]
    if named and present("author-contributions"){s("author-contributions");parbreak()}
    statement("Ethics approval and consent to participate","ethics",safe:"ethics-blind",confirmed:g("ethics_na",d:false),otherwise:[Not applicable.])
    statement("Consent for publication","consent",safe:"consent-blind",confirmed:g("consent_na",d:false),otherwise:[Not applicable.])
    statement("Availability of data","data-availability",safe:"data-availability-blind",confirmed:g("data_na",d:false),otherwise:[Not applicable.])
    statement("AI Tools Statement","ai-declaration",safe:"ai-declaration-blind",confirmed:g("ai_none",d:false),otherwise:[The authors confirm that no artificial intelligence (AI) tools were used in the preparation of this manuscript.])
    if named{section("Further disclosure","further-disclosure")}else{section("Further disclosure","further-disclosure-blind")}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:9.5pt,leading:1.5pt,entry-spacing:6pt,hanging-indent:21.25pt)}
    else{s("bib_manual")}
  }
  let appendix(material,online:false)=if has(material){
    let p=material.at("children",default:(material,))
    let cuts=range(p.len()).filter(i=>p.at(i).func()==heading and p.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:p.len())}else{p.len()}
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
      {
        set figure(numbering:n=>if online{"S"+str(n)}else{letter+"."+str(n)})
        set math.equation(numbering:n=>[(#if online{"S"+str(n)}else{letter+"."+str(n)})])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([#if online{[Supporting information]}else{[Appendix #letter]}#if h.body!=[Appendix]{[: #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        p.slice(start,end).join()
      }
    }
  }
  let title-back()={
    set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
    set text(size:11pt)
    set par(justify:false,leading:2pt,spacing:6pt)
    if has(g("article_type")){block(g("article_type"))}
    title()
    if has(g("running_title")){block([Running title: #g("running_title")])}
    ident()
    heading(numbering:none)[Back matter]
    statements()
  }
  let cover()={
    set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
    set text(size:11pt)
    title(t:[Cover letter]);title()
    ident()
    if named{s("cover-letter")}
    statement("Conflict of interest","conflicts",safe:"conflicts-blind",confirmed:g("conflicts_none",d:false),otherwise:[The authors declare no conflicts of interest.])
  }
  let supplementary(include-refs:true)={
    title(t:[Supporting information]);title();ident()
    appendix(s("supplement"),online:true);if include-refs{refs()}
  }
  if mode=="title"{title-back()}
  else if mode=="cover"{cover()}
  else if mode=="supplement"{supplementary()}
  else{
    let front=head()
    set page(columns:2)
    set columns(gutter:5mm)
    context if oni-exceeds-page(front,columns:1,share:.63){page(columns:1,front)}
    else{place(top,scope:"parent",float:true,clearance:8pt,front)}
    s("body");s("figures");s("tables")
    statements()
    refs()
    appendix(s("appendix"))
    if named{section("Author biographies","author-biographies")}
    if present("supplement") and mode!="review-copy"{block([Supporting information is supplied separately.])}
    if mode=="review-copy"{
      set page(columns:1)
      if present("supplement"){pagebreak(weak:true);supplementary(include-refs:false)}
      if named and present("cover-letter"){pagebreak(weak:true);cover()}
    }
  }
}
