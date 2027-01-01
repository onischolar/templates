#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=1.5pt
  let pt=meta.lang_code in ("pt","pt-PT","pt-BR")
  let tr(p,e)=if pt{p}else{e}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:top+right,header:context{if has(g("running_title")){g("running_title")};h(1fr);counter(page).display("1")})
  set text(font:("Arial",)+latin-sans,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,[#strong([ #if c.kind==image {tr([Figura],[Figure])}else{c.supplement}#if n!=none{[ #n]}])#linebreak()#emph(c.body)])
  }
  set table(align:left+top,inset:(x:4pt,y:4pt))
  set footnote.entry(separator:none)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:e=>context if not query(<amp-table-symbol-note>).any(m=>m.value.loc==e.note.location()) and not query(<amp-source-note>).any(m=>m.value==e.note.location()){e}
  let table-body(body,general:none)=context{
    let start=here()
    counter("amp-table-symbol").update(0)
    {
      show footnote:f=>{
        counter("amp-table-symbol").step()
        context{
          let n=counter("amp-table-symbol").get().first()-1
          let mark=numbering("a",n+1)
          [#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body))<amp-table-symbol-note>]
        }
      }
      body
    }
    if has(general){block(width:100%,above:lead,[#emph(tr([Nota.],[Note.])) #general])}
    context for m in query(selector(<amp-table-symbol-note>).after(start).before(here())){
      block(width:100%,above:lead,[#super(m.value.mark) #m.value.body])
    }
  }
  let art-caption(kind,n,t)={
    if n!=none{block(width:100%,sticky:true,strong([#if kind==table{tr([Tabela],[Table])}else{tr([Figura],[Figure])} #n]))}
    if has(t){block(width:100%,sticky:true,emph(t))}
  }
  show: if mode in ("tables","figures","legends"){it=>it}else{oni-figures.with(layout:p=>context{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    if p.kind==table{table-body(p.body,general:p.note)}else{p.body}
    if not p.above{p.captions}
    if p.kind!=table and p.note!=none{block(width:100%,above:lead,p.note)}
    p.footnotes
  })}
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,text(size:12pt,weight:"bold",t)));if t==meta.title and has(g("title_secondary")){block(width:100%,align(center,text(size:12pt,weight:"bold",lang:if pt{"en"}else{"pt"},g("title_secondary"))))}}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let ident()=if named{
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name)).flatten().filter(has).dedup()
    let corr=authors.find(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    block(width:100%,align(center,authors.map(a=>{
      let marks=a.at("affiliation_list",default:()).map(u=>units.position(x=>x==u.name)).filter(x=>x!=none).map(x=>numbering("a",x+1))
      [#a.name#if marks.len()>0{super(marks.join(","))}#if corr!=none and a==corr{super[\*]}#if has(a.at("present_address",default:"")){footnote([#tr([Morada atual:],[Present address:]) #a.present_address])}]
    }).join([, ])))
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in authors{for v in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:""),a.at("note",default:"")){if has(v){block([#a.name: #v])}}}
    if corr!=none{block([#tr([Autor correspondente:],[Corresponding author:]) #corr.name #corr.at("email",default:"")])}
    for (l,v) in ((tr([Telefone],[Telephone]),g("correspondence_phone")),([Fax],g("correspondence_fax")),(tr([Morada postal],[Postal address]),g("correspondence_address"))){if has(v){block([#l: #v])}}
    section("contact-details",tr([Correspondência],[Correspondence]));section("author-note",tr([Nota do autor],[Author note]));section("prior-presentation",tr([Apresentação anterior],[Prior presentation]));section("previous-awards",tr([Prémios anteriores],[Previous awards]));section("originality",tr([Originalidade],[Originality]))
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let title-declarations()=if named{
    section("funding",tr([Financiamento],[Funding]))
    section("conflicts",tr([Conflitos de interesse],[Conflicts of interest]))
    section("ethics",tr([Proteção de pessoas e animais],[Human and animal protection]))
    section("ethical-confidentiality",tr([Confidencialidade dos dados],[Data confidentiality]))
    section("consent",tr([Consentimento informado],tr([Consentimento informado],[Informed consent])))
  }
  let declarations()={
    if named{section("acknowledgements",tr([Agradecimentos],[Acknowledgments]));section("author-contributions",tr([Contributo dos autores],[Authors’ contribution statement]))}
    section(safe("ai-declaration"),tr([Utilização de inteligência artificial],[Use of artificial intelligence]))
    section(safe("conflicts"),tr([Conflitos de interesse],[Conflicts of interest]))
    if named and not has(s("conflicts")) and g("no_competing_interests",d:false){heading(numbering:none,tr([Conflitos de interesse],[Conflicts of interest]));tr([Os autores declaram não ter conflitos de interesse.],[The authors declare no conflicts of interest.])}
    section(safe("funding"),tr([Suporte financeiro],[Financial support]))
    if named and not has(s("funding")) and g("no_funding",d:false){heading(numbering:none,tr([Suporte financeiro],[Financial support]));tr([Este trabalho não recebeu financiamento específico.],[This work received no specific grant.])}
    section(safe("data-availability"),tr([Disponibilidade de dados],[Data availability]))
  }
  let abstract()={
    let kind=g("article_type",d:"Original Article")
    let groups=((("background","objectives"),[Introdução],[Introduction]),(("methods",),[Métodos],[Methods]),(("results",),[Resultados],[Results]),(("discussion",),[Discussão],[Discussion]),(("conclusions",),[Conclusão],[Conclusion]))
    let plain=kind in ("Narrative Review","Short Report")
    for second in (false,true){
      let prefix=if second{"abstract-secondary"}else{"abstract"}
      let is-pt=if second{not pt}else{pt}
      let base=s(prefix)
      if has(base) or groups.any(x=>x.first().any(k=>has(s(prefix+"-"+k)))){
        heading(numbering:none,if is-pt{[Resumo]}else{[Abstract]})
        if has(base){text(lang:if is-pt{"pt"}else{"en"},base);parbreak()}
        if plain{let all=groups.map(x=>x.first().map(k=>s(prefix+"-"+k))).flatten().filter(has);if all.len()>0{text(lang:if is-pt{"pt"}else{"en"},all.join([ ]));parbreak()}}
        else{for (keys,lp,le) in groups{let vals=keys.map(k=>s(prefix+"-"+k)).filter(has);if vals.len()>0{block(text(lang:if is-pt{"pt"}else{"en"},[*#if is-pt{lp}else{le}:* #vals.join([ ])]))}}}
      }
      let words=if second{g("keywords_secondary")}else{meta.keywords_list.join("; ")}
      if has(words){block(width:100%,[*#if is-pt{[Palavras-chave]}else{[Keywords]}:* #words])}
    }
    section("trial-registration",tr([Registo do ensaio],[Trial registration]))
    section("key-messages",tr([Mensagens-chave],[Key messages]))
    section("key-messages-secondary",tr([Key messages],[Mensagens-chave]))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none,tr([Referências],[References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix(first-new-page:true,hidden:false)=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      if not hidden and (i>0 or first-new-page){pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:tr([Apêndice],[Appendix]),numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>if hidden{pdf.artifact([])}else{block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([#tr([Apêndice],[Appendix]) #letter#if has(h.body) and h.body!=tr([Apêndice],[Appendix]){[. #h.body]}]))}
        if cuts.len()==0{heading(tr([Apêndice],[Appendix]))}
        oni-run-in-headings(pieces.slice(start,end).join(),levels:(4,5))
      }
    }
  }
  let main-content()={
    let body=s("body")
    let ethical=s(safe("ethics"))
    let reporting=s("reporting-guidelines")
    let description()={section(safe("ethics"),tr([Aprovação ética],[Ethics approval]));section("reporting-guidelines",tr([Diretrizes de relato],[Reporting guidelines]));section("search-strategy-link",tr([Estratégia de pesquisa],[Search strategy]))}
    {
      set heading(numbering:none)
      if has(body) and (has(ethical) or has(reporting) or has(s("search-strategy-link"))){
        let items=body.at("children",default:(body,))
        let i=items.position(x=>x.func()==heading and x.depth<=2 and x.body in ([Methods],[METHODS],[Materials and Methods],[Material and methods],[Material and Methods],[Métodos],[Material e Métodos]))
        if i==none{body;description()}else{items.slice(0,i+1).join();description();items.slice(i+1).join()}
      }else if has(body){body}else{description()}
    }
    section(safe("ethical-confidentiality"),tr([Confidencialidade dos dados],[Data confidentiality]));section(safe("consent"),tr([Consentimento informado],[Informed consent]));section(safe("consent-publication"),tr([Consentimento para publicação],[Consent for publication]))
    s("tables");s("figures")
  }
  let collect(content,images:true,tables:false,move:false,source-only:false,tail:false)={
    let capture-one(f)=context{
      if (f.kind!=image or not images) and (f.kind!=table or not tables){if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<amp-art>])
      if not source-only{
        if move{block(width:100%,above:6pt,below:6pt,align(center,[#text(if pt{"--- inserir "}else{"--- insert "})#f.supplement#if n!=none{[ #n]}#text(if pt{" aqui ---"}else{" about here ---"})]))}else{f}
      }
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if source-only{pdf.artifact(capture-one(f))}else{capture-one(f)}
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none))<amp-art>]}
        #if tables and not source-only and not tail{block(width:100%,above:6pt,below:6pt,align(center,text(if pt{"--- inserir tabela aqui ---"}else{"--- insert table about here ---"})))}
      ])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        set heading(bookmarked:false,outlined:false)
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<amp-source-note>])}
        show image:none
        content
      }else{content}
    }else{content}
  }
  let art(kind,display:false)=context{
    set par.line(numbering:none)
    let items=query(<amp-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not display and kind==image and items.len()>0{heading(numbering:none,tr([Legendas das figuras],[Figure legends]))}
    for (i,x) in items.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        if kind==table{
          art-caption(table,x.n,x.caption)
          align(left,table-body(x.body,general:x.note))
        }else{align(center,x.body);if x.n!=none{block(width:100%,strong([#tr([Figura],[Figure]) #x.n]))}}
      }else if kind==image and x.caption!=none{art-caption(image,x.n,x.caption)}
      if (not display or kind==table) and x.translated!=none{block(x.translated)}
      if not display and kind!=table and x.note!=none{block(x.note)}
      if (not display or kind==table or mode=="figures") and x.footnotes!=none{x.footnotes}
    }
    if kind==image and not display{section("figure-legends",tr([Legendas adicionais],[Additional figure legends]))}
  }

  if mode=="title"{title();ident();title-declarations()}
  else if mode=="graphical"{s("graphical-abstract")}
  else if mode=="cover"{title(t:tr([Carta de apresentação],[Cover letter]));title();ident();if named{s("cover-letter")}}
  else if mode in ("figures","legends","tables"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>if mode=="tables"{none}else{e}
    if mode!="legends"{title(t:if mode=="tables"{tr([Tabelas],[Tables])}else{tr([Figuras],[Figures])})}
    collect({s("body");s("tables");s("figures")},images:true,tables:true,source-only:true)
    art(if mode=="tables"{table}else{image},display:mode!="legends")
  }
  else if mode=="supplement"{title(t:tr([Material suplementar],[Supplemental Digital Content]));title();s("supplement");section("supplement-legends",tr([Legendas da informação suplementar],[Supporting information legends]));refs()}
  else{
    title()
    if named{ident()}
    abstract()
    collect(main-content(),images:true,tables:true,move:true,tail:false)
    declarations()
    refs()
    appendix()
    section("reporting-checklist",tr([Lista de verificação],[Reporting checklist]))
    context if query(<amp-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);art(image)}
    context if query(<amp-art>).any(m=>m.value.kind==table){pagebreak(weak:true);art(table,display:true)}
    if mode=="complete"{
      context if query(<amp-art>).any(m=>m.value.kind==image){pagebreak(weak:true);art(image,display:true)}
      section("supplement",tr([Informação suplementar],[Supporting information]))
      section("supplement-legends",tr([Legendas da informação suplementar],[Supporting information legends]))
      if named{section("cover-letter",tr([Carta de apresentação],[Cover letter]))}
      section("graphical-abstract",tr([Resumo gráfico],[Graphical abstract]))
    }else{
      if has(s("supplement")) or has(s("supplement-legends")){block(tr([A informação suplementar é entregue em separado.],[Supporting information is supplied separately.]))}
      if named and has(s("cover-letter")){block(tr([A carta de apresentação é entregue em separado.],[The cover letter is supplied separately.]))}
            if has(s("graphical-abstract")){block(tr([O resumo gráfico é entregue em ficheiro separado.],[Graphical abstract is supplied separately.]))}
    }
  }
}
