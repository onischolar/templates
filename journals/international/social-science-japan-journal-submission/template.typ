#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:0.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right, header-ascent:0.5in)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:0.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  show quote.where(block:true):set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
  set heading(numbering:if g("number_sections",d:true){"1.1"}else{none})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show ref:it=>if it.element!=none and it.element.func()==heading {link(it.target,it.element.body)}else{it}
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:it=>context{
    if it.kind in (image,table){
      block(width:100%,sticky:it.position==top,[#strong[#it.supplement #it.counter.display(it.numbering)]#linebreak()#emph(it.body)])
    }else{it}
  }
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  show footnote.entry:e=>context{if mode not in ("figures","tables","captions") and not query(<submission-source-footnote>).any(x=>x.value==e.note.location()) and not query(<export-table-note>).any(x=>x.value.loc==e.note.location()){e}}
  show:oni-figures
  let graphic-alt(c, panel-caption:"")={
    if c==none{return ()}
    if c.func()==image{
      let value=c.at("alt",default:none)
      return (if value==panel-caption{none}else{value},)
    }
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    let local-caption=panel-caption
    if c.func()==align and c.has("body"){
      let values=c.body.at("children",default:())
      if values.any(v=>v.func()==image){
        let blocks=values.filter(v=>v.func()==block)
        if blocks.len()>0{local-caption=number-text(blocks.first().body).replace(regex("^\\([a-z]\\)\\s*"),"")}
      }
    }
    children.map(x=>graphic-alt(x,panel-caption:local-caption)).flatten()
  }
  show figure.where(kind:image): f=>{
    f
    let vals=graphic-alt(f.body)
    let cap=if f.caption==none{""}else{number-text(f.caption.body)}
    let missing(x)=x in (none,"",cap)
    let supplied=vals.filter(x=>not missing(x)).dedup()
    if supplied.len()>0{block([#strong[Alt text:] #supplied.join("; ")])}
    if vals.len()==0 or vals.any(missing){block([#strong[Alt text:] A distinct description of this image is required.])}
  }
  let table-body(body,after:none)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=numbering("a",n)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    if after!=none{after}
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  let capture(body, source-only:false, tables:false, images:true, cues:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=actual-alt(original,if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if not source-only and cues{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Table #n here\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(left,text("<Figure "+str(n)+" near here>")))}

        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>if tables{
        pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>#if not source-only and cues{block(width:100%,above:6pt,below:6pt,align(center,[Uncaptioned table supplied separately.]))}])
      }
      if source-only{
        set heading(outlined:false,bookmarked:false)
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        body
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false, captions-only:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if captions-only and rows.len()>0 and mode!="captions"{pagebreak(weak:true);heading(numbering:none,if kind==image{[Figure captions]}else{[Table captions]})}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table and i>0) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==table{[Table ]}else{[Figure ]}#str(r.n)]#linebreak()#if r.title!=none{emph(r.title)}])}
      if captions-only{caption;if kind==image{let alts=r.alt-values.filter(has);block([Alt text: #if alts.len()>0{alts.join("; ")}else{[Description not supplied.]}])}}else if kind==table{caption;table-body(r.body)}else if artwork{
        {
          set figure(supplement:[Figure],numbering:_=>r.n,alt:if has(r.alt){r.alt}else{number-text(r.supplement)+" "+if r.n==none{""}else{str(r.n)}})
          show figure.where(kind:image):set figure(supplement:[Figure])
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let decl(t,k)={
    let safe=k+"-blind"
    if named and available(k){sect(t,k)}
    else if available(safe){sect(t,safe)}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,x) in (("Present address",a.at("present_address",default:"")),("Department",a.at("department",default:"")),("Location",a.at("location",default:"")),("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Author note",a.at("note",default:""))){if has(x){block([#lab: #x])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Author note","author-note");sect("Contact details","contact-details");sect("Present address details","present-address")
    sect("Funding","funding");sect("Acknowledgments","acknowledgements");sect("Author contributions","author-contributions")
    sect("Declaration of interest statement","conflicts")
    sect("Author biographies","biography")
    
  }
  let count()=if has(g("word_count")){block([#if meta.lang_code=="ja"{[総文字数:]}else{[Word count:]} #g("word_count")])}
  let af()={
    if available("abstract"){heading(numbering:none,if meta.lang_code=="ja"{[要旨]}else{[Abstract]});{set par(first-line-indent:0pt);s("abstract")}}
    if meta.keywords_list.len()>0{block(width:100%,[#strong(if meta.lang_code=="ja"{[キーワード:]}else{[Keywords:]}) #meta.keywords_list.join(", ")])}
  }
  let references()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none,if meta.lang_code=="ja"{[参考文献]}else{[References]})
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    let bits=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    if cuts.len()==0{heading(numbering:none)[Appendix A];s("appendix")}
    else{
      if cuts.first()>0{bits.slice(0,cuts.first()).join()}
      for (i,start) in cuts.enumerate(){
        let stop=cuts.at(i+1,default:bits.len())
        heading(numbering:none,[Appendix #numbering("A",i+1). #bits.at(start).body])
        bits.slice(start+1,stop).join()
      }
    }
  }
  let supplementary()={sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption")}
  if mode=="title"{title();count();identity()}
  else if mode=="supplement"{title();supplementary();references()}
  else if mode=="graphical-abstract"{title();s("graphical-abstract")}
  else if mode=="cover"{title();if named{identity();sect("Cover letter","cover-letter")}}
  else if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
    capture({s("body");appendix()},source-only:true,tables:mode=="tables",images:mode!="tables")
    capture(s("tables"),source-only:mode!="tables",tables:mode=="tables",images:mode!="tables",cues:false)
    capture(s("figures"),source-only:mode!="figures",tables:mode=="tables",images:mode!="tables",cues:false)
    if mode=="tables"{deferred(table)}
    else if mode=="figures"{deferred(image,artwork:true)}
    else{deferred(image,captions-only:true);sect("Figure captions","figure-legends")}
  }
  else{
    title();count();if named{identity()}
    af()
    capture(s("body"),tables:true)
    if not named{decl("Declaration of interest statement","conflicts")}
    decl("Ethics statement","ethics")
    decl("Data availability statement","data-availability")
    if available("ai-declaration") or available("ai-declaration-blind"){
      heading(numbering:none)[Declaration of generative AI use]
      if named and available("ai-declaration"){s("ai-declaration")}else if available("ai-declaration-blind"){s("ai-declaration-blind")}
    }
    references();capture(appendix(),tables:true)
    capture({s("tables");s("figures")},tables:true,cues:false)
    deferred(table);deferred(image,artwork:true);sect("Figure captions","figure-legends")
    if mode=="complete"{supplementary();sect("Graphical abstract","graphical-abstract");if named{sect("Cover letter","cover-letter")}}
    else{
      if available("supplement") or available("supplementary-caption"){block([Supplementary materials are supplied separately.])}
      if available("graphical-abstract"){block([The graphical abstract is supplied separately.])}
      if named and available("cover-letter"){block([The cover letter accompanies the submission.])}
    }
  }
}
