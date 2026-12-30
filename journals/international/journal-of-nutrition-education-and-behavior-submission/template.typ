#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:none,header:context{
    let starts=query(<jneb-body-start>)
    if starts.len()>0{let n=here().page()-starts.first().location().page()+1;if n>0{align(right,str(n))}}
  })
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:15.6pt,below:27.6pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,sticky:true,below:55.2pt,align(center,strong(upper(h.body))))
  show heading.where(level:3):h=>strong([#h.body#if not number-text(h.body).ends-with("."){[.]} ])
  show heading.where(level:4):h=>strong([#h.body])
  set math.equation(numbering:"(1)")
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show table.cell:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show raw:set par.line(numbering:none)
  show raw.where(block:true):oni-raw-block
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let ident()=if named{
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,x) in (("Present address",a.at("present_address",default:"")),("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(x){block([#lab: #x])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Author credentials","author-credentials");sect("Contact details","contact-details");sect("Present address details","present-address");sect("Author note","author-note")
  }
  let titlepage()={title();block([Research Article]);ident();if named{if available("acknowledgements") or available("funding"){heading(numbering:none)[Acknowledgments];s("acknowledgements");s("funding");parbreak()};sect("Conflicts of interest","conflicts");sect("Permissions","permissions")}}
  let abstract()={
    let qualitative=g("abstract_type")=="qualitative"
    let fields=(("Objective",("abstract-objective","abstract-objectives")),("Design",("abstract-design",)),("Setting",("abstract-setting",)),("Participants",("abstract-participants",)),(if qualitative{"Intervention"}else{"Intervention(s)"},("abstract-intervention",)),(if qualitative{"Phenomenon of Interest and Variables"}else{"Variables Measured"},if qualitative{("abstract-phenomenon","abstract-variables")}else{("abstract-variables","abstract-phenomenon")}),("Analysis",("abstract-analysis",)),("Results",("abstract-results",)),("Conclusions and Implications",("abstract-conclusion","abstract-conclusions")))
    if available("abstract"){s("abstract");parbreak()}
    for (lab,ks) in fields{if ks.any(available){block(width:100%,[#strong(lab): #ks.filter(available).map(s).join([ ])])}}
    if has(g("abstract_word_count")){block(width:100%,[(#g("abstract_word_count") words)])}
    if meta.keywords_list.len()>0{block(width:100%,[*Key words:* #meta.keywords_list.join(", ")])}
  }
  show footnote:f=>[ (#f.body)]
  show footnote.entry:none
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.35in)}else{s("bib_manual")}
  }
  let safe(k,b)=if named{k}else{b}
  let method-keys=(safe("ethics","ethics-blind"),safe("consent-participate","consent-blind"),safe("reflexivity","reflexivity-blind"))
  let methods-extra()=for (i,k) in method-keys.enumerate(){if available(k){block([#strong(("Ethics approval","Consent","Reflexivity").at(i)): #s(k)])}}
  let flow()={
    let sequence=(("introduction","Introduction"),("methods","Methods"),("results","Results"),("discussion","Discussion"),("implications","Implications for Research, Practice and Policy"))
    let keys=sequence.map(p=>p.first())
    let b=s("body")
    let bits=if available("body"){b.at("children",default:(b,))}else{()}
    let groups=()
    let group=(head:none,items:())
    for item in bits{
      if item.func()==heading and item.depth==1{if group.head!=none or group.items.len()>0{groups.push(group)};group=(head:item,items:())}else{group.items.push(item)}
    }
    if group.head!=none or group.items.len()>0{groups.push(group)}
    let matches(h)=if h==none{()}else{
      let k=lower(number-text(h.body))
      if k in ("results and discussion","results & discussion"){("results","discussion")}
      else{let k=(background:"introduction",method:"methods","materials and methods":"methods",methodology:"methods","implications for research, practice and policy":"implications","implications for research practice and policy":"implications").at(k,default:k);if k in keys{(k,)}else{()}}
    }
    let represented=groups.map(x=>matches(x.head)).flatten()
    let emitted=()
    for group in groups{
      let match=matches(group.head)
      if match.len()>0{
        let at=keys.position(k=>k==match.first())
        for (key,h) in sequence.slice(0,at){if key not in represented and key not in emitted{
          if available(key){sect(h,key)}
          if key=="methods" and method-keys.any(available){if not available(key){heading(numbering:none)[Methods]};methods-extra()}
          emitted.push(key)
        }}
      }
      if group.head!=none{group.head}
      for key in match{if key not in emitted and available(key){s(key);parbreak()}}
      oni-run-in-headings(group.items.join(),levels:(3,))
      if "methods" in match and "methods" not in emitted{methods-extra()}
      emitted+=match
      parbreak()
    }
    for (key,h) in sequence{if key not in emitted{
      if available(key){sect(h,key)}
      if key=="methods" and method-keys.any(available){if not available(key){heading(numbering:none)[Methods]};methods-extra()}
    }}
    s("tables");s("figures")
  }
  let records(kind)=query(<jneb-art>).map(m=>m.value).filter(r=>r.kind==kind)
  let caption-mark(kind,loc)={
    let rows=records(kind)
    let index=rows.position(r=>r.origin==loc)
    let label=if kind==table{[Table]}else{[Figure]}
    if rows.len()>1 and index!=none{[#label #(index+1)]}else{label}
  }
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==figure and e.kind in (table,image) and records(e.kind).any(x=>x.origin==e.location()){link(e.location(),caption-mark(e.kind,e.location()))}else{r}
  }
  let capture(body,source-only:false)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if f.kind in (table,image){
        let p=oni-parts(f)
        let item=(kind:f.kind,origin:f.location(),body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes})
        pdf.artifact([#metadata(item)<jneb-art>])
        if not source-only{block(width:100%,above:6pt,below:6pt,[#caption-mark(f.kind,f.location()) is supplied separately.])}
      }else if not source-only{f}
    }
    show table:t=>context{
      pdf.artifact([#metadata((kind:table,origin:t.location(),body:t,title:none,translated:none,note:none,footnotes:none))<jneb-art>])
      if not source-only{block(width:100%,above:6pt,below:6pt,[#caption-mark(table,t.location()) is supplied separately.])}
    }
    if source-only{
      show text:none
      show raw:none
      show quote:q=>q.body
      show line:none
      show heading:none
      show ref:none
      show math.equation:none
      show image:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jneb-source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      show pagebreak:none
      set heading(outlined:false)
      set figure(alt:"Artwork")
      body
    }else{
      show footnote:f=>[ (#f.body)]
      body
    }
  }
  let replay(kind,legends-only:false,selected:0)=context{
    let rows=records(kind)
    if selected!=0 and selected>rows.len(){block([No table matches the selected number.])}
    for (i,r) in rows.enumerate(){
      if selected!=0 and selected!=i+1{continue}
      if not legends-only and i>0 and selected==0{pagebreak(weak:true)}
      if kind==table{
        block(width:100%,sticky:true,strong([#caption-mark(kind,r.origin)#if r.title!=none{[. #r.title]}]))
        let note-counter=counter("jneb-table-note")
        note-counter.update(0)
        {
          show footnote:f=>context{
            note-counter.step()
            context{let n=note-counter.get().first();[#metadata((table:i,index:n,body:f.body,origin:f.location()))<jneb-table-note>#super(numbering("a",n))]}
          }
          block(width:100%,breakable:true,r.body)
        }
        context{for n in query(<jneb-table-note>).map(x=>x.value).filter(n=>n.table==i){block(width:100%,[#super(numbering("a",n.index)) #n.body])}}
      }else{
        if not legends-only{align(center,r.body)}
        if legends-only or mode in ("complete","figures"){block(width:100%,[#strong(caption-mark(kind,r.origin))#if r.title!=none{[. #r.title]}])}
      }
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let supplement()={sect("Appendix","appendix");sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption")}
  let cover()=if named{title();block([Research Article]);if has(g("word_count")){block([Word count: #g("word_count")])};if has(g("page_count")){block([Page count: #g("page_count")])};sect("Cover letter","cover-letter");sect("Suggested reviewers","suggested-reviewers");sect("Reviewers to exclude","excluded-reviewers");ident()}
  let declarations()={
    let ck=safe("conflicts","conflicts-blind")
    if available(ck){if not named{sect("Declaration of interest",ck)}}else if g("conflict_status")=="none"{heading(numbering:none)[Declaration of interest];[No competing interests declared.]}
    sect("Data availability statement",safe("data-availability","data-availability-blind"))
    sect("Declaration of generative AI and AI-assisted technologies in the manuscript preparation process",safe("ai-declaration","ai-declaration-blind"))
  }
  let graphical()=if available("graphical-abstract"){if mode=="complete"{s("graphical-abstract")}else{show figure:f=>f.body;align(center,s("graphical-abstract"))}}
  if mode=="title"{titlepage()}
  else if mode=="abstract"{abstract()}
  else if mode=="cover"{cover()}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode=="practice-points"{sect("Practice Points","practice-points")}
  else if mode=="response"{if named{sect("Detailed Response to Reviewers","response-to-reviewers")}}
  else if mode=="graphical-abstract"{graphical()}
  else if mode in ("table","figures"){
    capture(flow(),source-only:true)
    if mode=="table"{replay(table,selected:g("table_number",d:1))}else{replay(image)}
  }else{
    if named{titlepage();if available("body") or available("abstract"){pagebreak(weak:true)}}
    if mode=="complete"{abstract();pagebreak(weak:true)}
    pdf.artifact([#metadata(none)<jneb-body-start>])
    set par.line(numbering:if g("line_numbers",d:true) and mode=="manuscript"{"1"}else{none},numbering-scope:"document",number-margin:left,number-clearance:12pt)
    capture(flow())
    declarations();refs()
    context{if records(image).len()>0 or available("figure-legends"){pagebreak(weak:true);heading(numbering:none)[Figure captions]}}
    replay(image,legends-only:true);s("figure-legends")
    if mode=="complete"{
      pagebreak(weak:true);replay(table)
      pagebreak(weak:true);replay(image)
      supplement()
      sect("Practice Points","practice-points")
      if available("graphical-abstract"){pagebreak(weak:true);graphical()}
      if named{sect("Detailed Response to Reviewers","response-to-reviewers");if ("cover-letter","suggested-reviewers","excluded-reviewers").any(available){pagebreak(weak:true);cover()}}
    }else{
      if available("abstract") or ("abstract-objective","abstract-design","abstract-results").any(available){block([The abstract is supplied separately.])}
      if ("appendix","supplement","supplementary-caption").any(available){block([Supplementary material is supplied separately.])}
      if available("practice-points"){block([Practice Points are supplied separately.])}
      if available("graphical-abstract"){block([The graphical abstract is supplied separately.])}
      if named and (available("cover-letter") or available("response-to-reviewers")){block([The cover letter and response to reviewers accompany the submission.])}
    }
  }
}
