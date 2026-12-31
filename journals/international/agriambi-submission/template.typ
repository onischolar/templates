#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let lang=meta.lang_code
  let tr(pt,en)=if lang=="pt"{pt}else{en}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:meta.at("title",default:""),author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:30mm,right:30mm),header:context{
    set par.line(numbering:none)
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:1.5pt)
    let n=counter(page).get().first()
    if n==1{align(right,str(n))}
    else{
      let run=if calc.rem(n,2)==0{if has(g("running_title")){g("running_title")}else{meta.title}}else if named and authors.len()>0{authors.first().name+if authors.len()>1{" et al."}else{""}}else{""}
      let short=if has(run) and measure(text(run)).width<=125mm{run}else{""}
      grid(columns:(1fr,auto),align:(center,right),text(short),strong(str(n)))
      v(2pt)
      line(length:100%,stroke:.35pt)
    }
  })
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(leading:lead,spacing:lead,first-line-indent:(amount:5mm,all:true),justify:true)
  set par.line(numbering:if g("line_numbers",d:"on")=="on" and mode in ("main","complete"){n=>text(size:9pt,str(n))}else{none},numbering-scope:"document",number-clearance:7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:lead+12pt,below:lead,sticky:true)
  show heading.where(level:1):h=>block(width:100%,above:lead+12pt,below:lead,sticky:true,align(center,upper(h.body)))
  set image(width:87.5mm)
  set table(align:left+top,inset:(x:5pt,y:4pt))
  let table-body(t)={
    if t.func()!=table or not t.columns.all(c=>c==auto) or t.has("label"){t}
    else{
      let (children,columns,..options)=t.fields()
      let count=columns.len()
      let width=if count<=4{87.5mm}else{180mm}
      align(center,block(width:width,breakable:true,table(columns:range(count).map(_=>1fr),..options,..children)))
    }
  }
  show table:set par.line(numbering:none)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:11.7pt,spacing:11.7pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  set figure.caption(position:top,separator:[. ])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show:oni-figures.with(layout:p=>{
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:11.7pt,spacing:11.7pt,justify:false)
    let caption=(if p.number!=none{strong(p.number)}else{[]})+(if p.number!=none and p.title!=none{[. ]}else{[]})+(if p.title!=none{p.title}else{[]})
    let label()=if caption!=[]{block(width:100%,above:8pt,below:4pt,sticky:true,align(left,caption))}
    let body=if p.kind==table{table-body(p.body)}else{p.body}
    if p.kind==table{
      label()
      context{
        let key=here()
        let seq=counter("agriambi-table-note-seq")
        seq.update(0)
        {
          show footnote:f=>{
            seq.step()
            context{
              let n=seq.get().first()
              pdf.artifact([#metadata(f.location())<agriambi-note-suppress>])
              pdf.artifact([#metadata((key:key,n:n,body:f.body))<agriambi-table-note>])
              super(str(n))
            }
          }
          body
        }
        context for m in query(<agriambi-table-note>).map(x=>x.value).filter(v=>v.key==key){
          block(width:100%,text(size:9pt)[#super(str(m.n)) #m.body])
        }
      }
    }else if p.above{label();body}else{body;label()}
    if p.translated!=none{block(width:100%,above:4pt,p.translated)}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  })
  set footnote.entry(separator:[])
  show footnote.entry:e=>context{if not query(<agriambi-note-suppress>).any(m=>m.value==e.note.location()){e}}
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let title(t)=if has(t){block(width:100%,above:10pt,below:12pt,sticky:true,align(center,strong(t)))}
  let combine(a,b)=if not has(a){b}else if not has(b)or a==b{a}else{a;parbreak();b}
  let people()=if named{
    let offset=if has(g("research_institution")){2}else{1}
    let names=authors.enumerate().map(((i,a))=>[
      #a.name#super(str(i+offset))#if a.at("corresponding",default:false) or authors.len()==1{super("*")}
    ])
    if names.len()>0{block(width:100%,align(center,names.join([; ])))}
    if has(g("research_institution")){block(width:100%)[#super("1") #g("research_institution")]}
    for (i,a) in authors.enumerate(){
      let units=a.affiliation_list.map(u=>u.name).filter(has).join("; ")
      if has(units) or has(a.at("email",default:"")) or has(a.at("orcid",default:"")){
        block(width:100%)[#super(str(i+offset)) #units
          #if has(a.at("orcid",default:"")){[ ORCID: #a.orcid]}#if has(a.at("email",default:"")){[ — #a.email]}]
      }
    }
  }
  let field(k,v)=if has(v){block(width:100%)[#strong(k) #v]}
  let fronts()={
    {set par.line(numbering:none);align(center,image("journal-banner.jpg",width:180mm,alt:"Revista Brasileira de Engenharia Agrícola e Ambiental, bilingual journal masthead and ISSN 1807-1929"))}
    block(width:100%,align(right,strong(if g("article_type",d:"original")=="review"{[Literature Review]}else{[Original Article]})))
    if has(meta.title){title([#meta.title#if named and has(g("research_institution")){super("1")}])}
    if named{people()}
    {
      set par(first-line-indent:0pt,justify:true)
      field([HIGHLIGHTS:],s("highlights"))
      let abs=combine(s("abstract"),s("abstract-en"))
      if has(abs){field([ABSTRACT:],abs)}
      field([Key words:],meta.keywords_list.join(", "))
      title(g("title_pt"))
      if has(s("abstract-pt")){field([RESUMO:],s("abstract-pt"))}
      field([Palavras-chave:],g("keywords_pt"))
    }
  }
  let refs()=if has(s("bibliography")){
    heading(numbering:none,[Literature Cited])
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0pt)
  }
  let artwork-node(el)=el.func() in (figure,table) or (el.has("child") and el.child.func()==(context none).func())
  let chunks(c)=if not has(c){()}else{
    let out=()
    let run=[]
    for el in c.at("children",default:(c,)){
      if el.func()==parbreak or artwork-node(el){
        if has(run){out+=((body:run,art:false),);run=[]}
        if artwork-node(el){out+=((body:el,art:true),)}
      }else{run+=el}
    }
    if has(run){out+=((body:run,art:false),)}
    out
  }
  let references(c)={
    if c.func()==ref{return(c.target,)}
    if c.has("children"){return c.children.map(references).flatten()}
    if c.has("body"){return references(c.body)}
    if c.has("child"){return references(c.child)}
    ()
  }
  let inline-artwork(c)=context{
    let primary=chunks(c)
    let external=("tables","figures").map(k=>chunks(s(k))).flatten()
    if external.len()==0 and not primary.any(x=>x.art){c;return}
    let records=primary+external
    let observed=query(<bh-inline-art>).map(x=>x.value)
    let targets=records.enumerate().map(((i,x))=>{
      let seen=observed.filter(y=>y.index==i and y.target!=none)
      if seen.len()==1 and (x.art or i>=primary.len()) and observed.filter(y=>y.target==seen.first().target).len()==1{seen.first().target}
    })
    let destinations=targets.map(t=>if t!=none{primary.position(p=>not p.art and t in references(p.body))})
    let emit(i)={
      show figure:f=>context{
        if f.kind in (image,table) and f.has("label"){pdf.artifact([#metadata((index:i,target:f.label))<bh-inline-art>])}
        f
      }
      records.at(i).body
      parbreak()
    }
    for i in range(primary.len()){
      if destinations.at(i)==none{emit(i)}
      for k in range(records.len()).filter(k=>destinations.at(k)==i){emit(k)}
    }
    for i in range(primary.len(),records.len()).filter(i=>destinations.at(i)==none){emit(i)}
  }
  let appendix-items(c)=if not has(c){()}else{
    let pieces=c.at("children",default:(c,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    range(calc.max(cuts.len(),1)).map(i=>{
      let begin=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      (content:pieces.slice(begin,end).join(),add:cuts.len()==0)
    })
  }
  let appendix()={
    let items=appendix-items(s("appendix")).map(x=>(..x,caption:tr([Apêndice],[Appendix])))+appendix-items(s("annexes")).map(x=>(..x,caption:tr([Anexo],[Annex])))
    for (i,p) in items.enumerate(){
      let letter=numbering("A",i+1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      counter(heading).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:p.caption)
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong[#p.caption #letter. #h.body])
        show figure:set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if p.add{heading(level:1)[#tr([Material adicional],[Additional material])]}
        p.content
      }
    }
  }
  let declaration(k,t,required:false)={
    let c=s(if named{k}else{"anonymous-"+k})
    if has(c){section(if named{k}else{"anonymous-"+k},t)}
    else if required and has(s("body")){heading(numbering:none,t);emph([Not supplied.])}
  }
  let funding()=if named{
    if has(s("funding")){section("funding",[Funding])}
    else if g("funding_status")=="none"{heading(numbering:none)[Funding];[This research has not received a specific grant from any funding agency in the public, commercial or non-profit sectors.]}
  }
  let conflict()={
    let c=combine(s(if named{"competing-interests"}else{"anonymous-competing-interests"}),s(if named{"conflicts"}else{"anonymous-conflicts"}))
    if has(c){heading(numbering:none)[Conflict of interest];c}
    else if g("conflict_status")=="none"{heading(numbering:none)[Conflict of interest];[The authors declare that they have no conflicts of interest.]}
    else if has(s("body")){heading(numbering:none)[Conflict of interest];emph([Not supplied.])}
  }
  let supplementary()={
    let supp=combine(s("supplementary"),s("supplementary-material"))
    if has(supp){heading(numbering:none)[Supplementary material];supp}
    if named{section("open-science",[Open science compliance])}
    appendix()
  }
  if mode=="supplement"{supplementary();refs();return}
  fronts()
  {
    show heading:h=>{
      h
      if lower(number-text(h.body)) in ("methods","material and methods","materials and methods"){s(if named{"ethics"}else{"anonymous-ethics"})}
    }
    inline-artwork(s("body"))
  }
  context{
    if not query(heading).any(h=>lower(number-text(h.body)) in ("methods","material and methods","materials and methods")){
      declaration("ethics",[Ethics approval])
    }
  }
  section("conclusions",[Conclusions])
  if named{
    if has(s("body")) or has(s("author-contributions")){
      heading(numbering:none)[Contribution of authors]
      if has(s("author-contributions")){s("author-contributions")}else{emph([Not supplied.])}
    }
  }else{section("anonymous-author-contributions",[Contribution of authors])}
  declaration("data-availability",[Data availability statement],required:true)
  conflict()
  if named{funding();section("acknowledgements",[Acknowledgments])}
  section("ai-use",[AI use])
  if named and has(s("open-science")){block(emph([The open science compliance information is in the Supplementary documents export.]))}
  refs()
  
  if has(s("appendix")) or has(s("annexes")) or has(s("supplementary")) or has(s("supplementary-material")) or named and has(s("open-science")){
    if mode=="complete"{pagebreak(weak:true);supplementary()}
    else{block(emph([Supplementary material is supplied separately. See the Supplementary documents export or the complete proof.]))}
  }
}
