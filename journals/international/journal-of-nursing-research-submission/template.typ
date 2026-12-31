#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],[ ],())
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let mode=m("document_part",d:"complete")
  let kind=m("article_type",d:"original")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let display=m("author_display_names").split(regex(";\\s*"))
  let credentials=m("author_credentials").split(regex(";\\s*"))
  let countries=m("author_countries").split(regex(";\\s*"))
  let name-at(i,a)=if has(display.at(i,default:"")){display.at(i)}else{a.name}
  let authors=people.enumerate().map(((i,a))=>name-at(i,a))
  let corr=people.filter(a=>a.at("corresponding",default:false))
  if corr.len()==0{let first=people.find(a=>has(a.at("email",default:"")));if first!=none{corr=(first,)}}
  set document(title:meta.title,author:authors)
  show:oni-academic-defaults.with(quote-inset:(left:.5in))
  set page(paper:"a4",margin:1in,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:15.6pt,below:15.6pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table).or(figure.where(kind:image)):set figure.caption(position:top)
  show figure.caption:it=>context if it.kind in (table,image){
    block(width:100%,sticky:true,below:4pt,align(left,[#strong[#it.supplement #it.counter.display(it.numbering)]#linebreak()#emph(it.body)]))
  }else{it}
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("tables","figures")
  show footnote.entry:e=>context{if mode not in ("tables","figures") and not query(<jnr-table-note>).any(x=>x.value.loc==e.note.location()) {e}}
  let table-body(body,after:none)=context{
    let start=here()
    counter("jnr-table-note").update(0)
    {
      show footnote:f=>{
        counter("jnr-table-note").step()
        context{
          let mark=numbering("a",counter("jnr-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<jnr-table-note>]
        }
      }
      body
    }
    if after!=none{after}
    context for q in query(selector(<jnr-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(q.value.mark) #q.value.body])}
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{v(6pt,weak:true)+p.captions})
      if has(p.note){block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let field(label,k,level:1)=if has(s(k)){heading(level:level,numbering:none,label);s(k);parbreak()}
  let safe(label,k,level:1)=if named and has(s(k)){field(label,k,level:level)}else{field(label,k+"-blind",level:level)}
  let title()=if has(meta.title){block(width:100%,sticky:true,below:15.6pt,align(center,strong(meta.title)))}
  let authors-page()={
    title()
    set par(first-line-indent:0pt)
    if named{
      for (i,a) in people.enumerate(){
        block(width:100%,sticky:true,[#strong(name-at(i,a)) #if has(credentials.at(i,default:"")){credentials.at(i)}])
        for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){block(u.name)}}
        if has(countries.at(i,default:"")){block(countries.at(i))}
      }
      for a in corr{
        block(width:100%,[*Correspondence:* #a.name])
        for (label,v) in (([Address],a.at("address",default:"")),([Telephone],a.at("phone",default:"")),([Mobile],m("correspondence_cell")),([Fax],m("correspondence_fax")),([Email],a.at("email",default:""))){if has(v){block([#label: #v])}}
      }
      heading[Author contributions]
      for (label,k) in (([Study conception and design],"conception-design"),([Data collection],"data-collection"),([Data analysis and interpretation],"data-analysis"),([Drafting of the article],"drafting"),([Critical revision of the article],"critical-revision")){if has(s(k)){block([#strong(label): #s(k)])}}
      if has(s("author-contributions")){s("author-contributions")}
      heading[Conflicts of Interest and Source of Funding:]
      if has(s("conflicts")){s("conflicts")}else if m("coi_status")=="none"{[None declared.]}
      if has(s("funding")){s("funding")}
    }
  }
  let abstracts()={
    let pairs=(("Background","abstract-background"),("Purpose","abstract-purpose"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusions / Implications for Practice","abstract-conclusions"))
    if has(s("abstract")) or pairs.any(p=>has(s(p.at(1)))){
      heading[Abstract]
      set par(first-line-indent:0pt)
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,k) in pairs{if has(s(k)){block(width:100%,[#strong(label): #s(k)])}}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let disclosures()={
    safe([Ethics approval],"ethics",level:2)
    safe([AI disclosure],"ai-declaration",level:2)
  }
  let raw-marker(t)={
    pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none))<jnr-display>])
    block(width:100%,above:6pt,below:6pt,[Uncaptioned table is supplied separately.])
  }
  let raw-block(c)=if has(c){
    for e in c.at("children",default:(c,)){
      if mode=="main" and e.func()==table{raw-marker(e)}else{e}
    }
  }
  let body()={
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(e=>e.func()==heading and e.at("depth",default:1)==1 and e.body in ([Methods],[METHODS],[Materials and methods],[Materials and Methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    for (i,e) in items.enumerate(){if stop!=none and i==stop{disclosures()};if mode=="main" and e.func()==table{raw-marker(e)}else{e}}
    if stop==none{disclosures()}
  }
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading[References]
    if has(s("bib_manual")){s("bib_manual")}
    let langs=(zh:[Chinese],ja:[Japanese],ko:[Korean],fr:[French],de:[German],es:[Spanish],pt:[Portuguese],it:[Italian],ru:[Russian],ar:[Arabic],tr:[Turkish],vi:[Vietnamese],id:[Indonesian],ms:[Malay],nl:[Dutch],pl:[Polish],ro:[Romanian],th:[Thai],uk:[Ukrainian],he:[Hebrew],el:[Greek],fi:[Finnish],sv:[Swedish],no:[Norwegian],da:[Danish],cs:[Czech],hu:[Hungarian],hr:[Croatian])
    let entries=slots.bib_entries.map(e=>{
      let name=langs.at(e.lang.split("-").first(),default:"")
      if has(name){e+(body:e.body+[ (Original work published in #name)])}else{e}
    })
    oni-bib-default(mode:"hanging",entries:entries,hanging-indent:.5in,leading:15.6pt,entry-spacing:15.6pt)
  }
  let appendices()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:n=>[Supplementary Appendix S#n],supplement:[Supplementary Appendix])
    set figure(numbering:"S1")
    s("appendix")
  }
  let main-content()={body();s("figures");raw-block(s("tables"))}
  let capture(c,source-only:false)={
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:f.at("alt",default:none)))<jnr-display>])
        if not source-only{block(width:100%,above:6pt,below:6pt,align(left,[#f.supplement #n is supplied separately.]))}
      }else if not source-only{f}
    }
    if not source-only{
      show table:none
      c
    }else{
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none))<jnr-display>])
      set heading(outlined:false,bookmarked:false)
      show text:none
      show raw:none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jnr-source-note>])}
      show list:none
      show enum:none
      show parbreak:none
      show pagebreak:none
      c
    }
  }
  let deferred(k,captions:false)=context{
    let rows=query(<jnr-display>).map(m=>m.value).filter(r=>r.kind==k)
    for (i,r) in rows.enumerate(){
      if not captions and i>0{pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,sticky:true,below:6pt,[#strong[#r.supplement #r.n] #linebreak()#emph(r.title)])}
      if captions{caption}
      else if k==table{caption;table-body(r.body)}
      else{
        set figure(supplement:r.supplement,numbering:if r.n==none{none}else{_=>r.n},alt:if has(r.alt){r.alt}else{"Figure "+str(r.n)})
        oni-figure(r.body,kind:image,caption:r.title)
      }
      if has(r.translated){block(r.translated)}
      if has(r.note){block(r.note)}
      if has(r.footnotes){r.footnotes}
    }
  }
  let supplement()={
    heading[Supplementary material]
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(supplement:[Supplementary Figure],numbering:"S1")
    show figure.where(kind:table):set figure(supplement:[Supplementary Table],numbering:"S1")
    appendices();if has(s("supplement")){s("supplement")}
  }
  if mode=="title"{authors-page()}
  else if mode in ("tables","figures"){
    heading(if mode=="tables"{[Tables]}else{[Figures]})
    capture(main-content(),source-only:true)
    deferred(if mode=="tables"{table}else{image})
  }else if mode=="supplement"{title();supplement();refs()}
  else{
    let has-abstract=("abstract","abstract-background","abstract-purpose","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))) or meta.keywords_list.len()>0
    if mode=="complete" and named and (people.len()>0 or ("funding","conflicts","author-contributions").any(k=>has(s(k)))){authors-page();pagebreak(weak:true)}
    set page(numbering:"1",number-align:bottom+right) if not has-abstract
    if not has-abstract{counter(page).update(1)}
    title();abstracts()
    if has-abstract and (has(s("body")) or has(s("bibliography")) or has(s("bib_manual"))){pagebreak(weak:true)}
    set page(numbering:"1",number-align:bottom+right) if has-abstract
    if has-abstract{counter(page).update(1)}
    if mode=="main"{capture(main-content())}else{main-content()}
    heading[Data availability statement]
    let da=if named and has(s("data-availability")){s("data-availability")}else{s("data-availability-blind")}
    if has(da){da;parbreak()}
    if named{field([Acknowledgments],"acknowledgements")}
    if named and mode=="main"{if has(s("conflicts")) or m("coi_status")=="none"{heading[Conflicts of Interest and Source of Funding];if has(s("conflicts")){s("conflicts")}else{[None declared.]}};field([Funding],"funding")}
    if not named{field([Conflicts of interest],"conflicts-blind")}
    refs()
    if mode=="main"{
      context if query(<jnr-display>).len()>0{heading[Figure and table captions];deferred(image,captions:true);deferred(table,captions:true)}
      context if query(table).len()>0{block([Tables are supplied separately.])}
      field([Figure legends],"figure-legends");field([Table legends],"table-legends")
      if has(s("appendix")) or has(s("supplement")){block([Supplementary material is supplied separately.])}
    }else{
      field([Figure legends],"figure-legends");field([Table legends],"table-legends")
      if has(s("appendix")) or has(s("supplement")){supplement()}
    }
  }
}
