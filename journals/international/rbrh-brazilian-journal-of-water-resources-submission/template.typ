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
  let numbered=g("line_numbers",d:"yes")=="yes" and mode in ("main","complete")
  let category=g("article_type",d:"article")
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:30mm,right:30mm),numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(leading:lead,spacing:lead+6pt,first-line-indent:(amount:0pt,all:true),justify:true)
  set par.line(numbering:if numbered{n=>text(size:9pt,str(n))}else{none},numbering-scope:"document",number-clearance:7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:lead+12pt,below:lead,sticky:true)
  show heading.where(level:1):h=>block(width:100%,above:lead+12pt,below:lead,sticky:true,align(left,upper(h.body)))
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  show quote.where(block:true):q=>block(width:100%,inset:(left:12.7mm),above:12pt,below:12pt,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    q.body
    if q.attribution!=none{align(right,[— #q.attribution])}
  })
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  set figure.caption(position:top,separator:[. ])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show:oni-figures.with(layout:p=>{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:13pt,spacing:13pt,justify:false)
    let caption=(if p.number!=none{strong(p.number)}else{[]})+(if p.number!=none and p.title!=none{[. ]}else{[]})+(if p.title!=none{strong(p.title)}else{[]})
    let label()=if caption!=[]{block(width:100%,above:8pt,below:4pt,sticky:true,align(left,caption))}
    if p.above{label();p.body}else{p.body;label()}
    if p.translated!=none{block(width:100%,above:4pt,p.translated)}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  })
  set footnote.entry(separator:[])
  show footnote.entry:_=>[]
  show footnote:n=>[
    (#emph(tr([Nota de rodapé não admitida: incorpore este conteúdo ao texto ou à nota da tabela.],[Footnotes are not accepted: incorporate the following content into the text or a table note.])) #n.body)
  ]
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let title(t)=if has(t){block(width:100%,above:10pt,below:12pt,sticky:true,align(center,strong(t)))}
  let combine(a,b)=if not has(a){b}else if not has(b)or a==b{a}else{a;parbreak();b}
  let people()=if named{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
    let all=authors.map(units).flatten().dedup()
    let corr=g("corresponding_author")
    let names=authors.map(a=>{
      let ids=units(a).map(u=>str(all.position(x=>x==u)+1)).join(",")
      let star=(has(corr) and a.name==corr) or authors.len()==1
      [#a.name#if has(ids){super(ids)}#if star{super("*")}]
    })
    if names.len()>0{block(width:100%,align(center,names.join([; ])))}
    
    for (i,u) in all.enumerate(){block(width:100%)[#super(str(i+1)) #u]}
    if mode=="authorship" or mode=="complete"{
      for a in authors{
        if has(a.at("email",default:"")) or has(a.at("orcid",default:"")){
          block([#a.name: #a.at("email",default:"") #if has(a.at("orcid",default:"")){link("https://orcid.org/"+a.orcid)}])
        }
      }
    }
    section("correspondence",[Correspondence])
    let email=g("corresponding_email")
    if has(email){block([Correspondence: #email])}
  }
  let field(k,v)=if has(v){block(width:100%)[#strong(k) #v]}
  let fronts()={
    if category=="technical"{v(11mm);block(width:100%,align(center,strong(underline([TECHNICAL NOTE]))))}
    title(meta.title)
    if named{people()}
    {
      set par(first-line-indent:0pt,justify:true)
      
      let abs=combine(s("abstract"),s("abstract-en"))
      if has(abs){block(width:100%)[#strong[ABSTRACT] #linebreak() #abs]}
      field([Key words:],meta.keywords_list.join(", "))
      title(g("title_pt"))
      if has(s("abstract-pt")){block(width:100%)[#strong[RESUMO] #linebreak() #s("abstract-pt")]}
      field([Palavras-chave:],g("keywords_pt"))
    }
  }
  let refs()=if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:12.7mm)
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
    let c=s(if named{"conflicts"}else{"anonymous-conflicts"})
    if has(c){section(if named{"conflicts"}else{"anonymous-conflicts"},[Conflict of interest])}
    else if g("conflict_status")=="none"{heading(numbering:none)[Conflict of interest];[The authors declare that they have no conflicts of interest.]}
    else if has(s("body")){heading(numbering:none)[Conflict of interest];emph([Not supplied.])}
  }
  let authorship()={
    heading(numbering:none)[Authorship information]
    title(meta.title)
    people()
    if named{section("author-contributions",[Authors' contributions]);funding();section("acknowledgements",[Acknowledgments])}
    conflict()
    declaration("data-availability",[Data availability statement],required:false)
    declaration("ethics",[Ethics])
    if named{section("open-science",[Open science compliance])}
    section("ai-use",[AI use])
  }
  let method-label=[Materials and Methods]
  let ethics-content=s(if named{"ethics"}else{"anonymous-ethics"})
  let method-extra()={
    if has(ethics-content){block(width:100%)[#strong[Ethics approval:] #ethics-content]}
    if has(s("ai-use")){block(width:100%)[#strong[Declaration of AI use:] #s("ai-use")]}
  }
  let with-method-add(c,extra,enabled)={
    if not enabled{return c}
    let plain(v)=if v.func()==text{v.text}else if v.has("children"){v.children.map(plain).join("")}else if v.has("body"){plain(v.body)}else{""}
    let match-methods(v)=lower(plain(v)) in ("methods","method","methodology","materials and methods","material and methods","methodological procedures","metodologia","método","métodos","materiais e métodos","material e métodos","procedimentos metodológicos","metodología","materiales y métodos","procedimientos metodológicos")
    let done=false
    let out=[]
    for it in c.at("children",default:(c,)){
      out+=it
      if not done and it.func()==heading and match-methods(it.body){
        out+=parbreak()+extra()+parbreak()
        done=true
      }
    }
    if not done{out+=heading(numbering:none,method-label)+parbreak()+extra()+parbreak()}
    out
  }
  let supplementary()={
    section("supplementary-material",[Supplementary material])
  }
  if mode=="authorship"{authorship();return}
  if mode=="supplement"{supplementary();return}
  fronts()
  inline-artwork(with-method-add(s("body"),method-extra,has(ethics-content) or has(s("ai-use"))))
  section("conclusions",[Conclusions])
  if named{section("acknowledgements",[Acknowledgments]);funding()}
  declaration("data-availability",[Data availability])
  conflict()
  if named and has(s("open-science")){block(emph([The open science compliance information is in the Authorship export.]))}
  refs()
  if named{section("author-contributions",[Authors’ contributions])}
  appendix()
  if has(s("supplementary-material")){
    if mode=="complete"{pagebreak(weak:true);supplementary()}
    else{block(emph([Supplementary material is supplied separately. See the Supplementary material export or the complete proof.]))}
  }
  if mode=="complete"{pagebreak(weak:true);authorship()}
}
