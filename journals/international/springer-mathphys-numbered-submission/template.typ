#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {
    let result = slots
    for (original, safe) in (("competing-interests", "competing-interests-blind"), ("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show:oni-academic-defaults
  let named=not meta.is_blind
  let im=meta.at("target_journal",default:"cmp")=="inventiones"
  let archive=meta.at("target_journal",default:"cmp")=="archive"
  let mp=meta.at("target_journal",default:"cmp")=="mp"
  let nm=meta.at("target_journal",default:"cmp")=="nm"
  let ptrf=meta.at("target_journal",default:"cmp")=="ptrf"
  let target=meta.at("target_journal",default:"cmp")
  let pot=target=="pot"
  let cvpde=target=="cvpde"
  let ma=target=="ma"
  let jee=target=="jee"
  let jga=target=="jga"
  let bjma=target=="bjma"
  let aam=target=="aam"
  let jjiam=target=="jjiam"
  let jgeo=target=="jgeo"
  let rnt=target=="rnt"
  let coap=target=="coap"
  let nalg=target=="nalg"
  let amo=target=="amo"
  let ms=target=="ms"
  let jpdoa=target=="jpdoa"
  let amp=target=="amp"
  let rmsci=target=="rmsci"
  let bmms=target=="bmms"
  let optl=target=="optl"
  let sva=target=="sva"
  let ramanujan=target=="ramanujan"
  let afa=target=="afa"
  let agag=target=="agag"
  let rdm=target=="rdm"
  let bsmm=target=="bsmm"
  let bbms=target=="bbms"
  let rim=target=="rim"
  let jdde=target=="jdde"
  let jac=target=="jac"
  let annali=target=="annali"
  let cms=target=="cms"
  let ajm=target=="ajm"
  let jnmp=target=="jnmp"
  let jgo=target=="jgo"
  let pdea=target=="pdea"
  let sema=target=="sema"
  let bit=target=="bit"
  let acm=target=="acm"
  let caot=target=="caot"
  let next=target in ("metron","jacs-ceramic","mpag","camc","deds","mics","vjm","dcc") or target=="lmp" or caot or acm or sema or bit or pdea or jgo or jnmp or ajm or annali or cms or jac or pot or cvpde or ma or jee or jga or bjma or aam or jjiam or jgeo or rnt or coap or nalg or amo or ms or jpdoa or amp or rmsci or bmms or optl or sva or ramanujan or afa or agag or rdm or bsmm or bbms or rim or jdde
  let portal-target=target in ("deds","mics","dcc") or bit or ajm or ptrf or pot or jga or jgeo or jpdoa or amp or sva or ramanujan or agag or bbms or jdde
  let extra=mp or nm or ptrf or next
  let required-msc=target in ("lmp","mpag","camc","mics") or caot or sema or bit or pdea or jnmp or annali or cms or jac or mp or nm or ptrf or pot or cvpde or ma or jee or aam or jjiam or jgeo or rnt or amo or ms or jpdoa or amp or rmsci or bmms or sva or ramanujan or agag or rdm or bsmm or bbms or rim or jdde
  let mode=meta.at("document_part",default:"main")
  let venue=if next{("dcc":"Designs, Codes and Cryptography","vjm":"Vietnam Journal of Mathematics","mics":"Mathematics in Computer Science","camc":"Communications on Applied Mathematics and Computation","deds":"Differential Equations and Dynamical Systems","mpag":"Mathematical Physics, Analysis and Geometry","metron":"METRON","jacs-ceramic":"Journal of the Australian Ceramic Society","lmp":"Letters in Mathematical Physics","caot":"Complex Analysis and Operator Theory","acm":"Applied Composite Materials","sema":"SeMA Journal","bit":"BIT Numerical Mathematics","pdea":"Partial Differential Equations and Applications","jgo":"Journal of Global Optimization","jnmp":"Journal of Nonlinear Mathematical Physics","ajm":"Arabian Journal of Mathematics","annali":"Annali di Matematica Pura ed Applicata","cms":"Communications in Mathematics and Statistics","jac":"Journal of Algebraic Combinatorics","pot":"Potential Analysis","cvpde":"Calculus of Variations and Partial Differential Equations","ma":"Mathematische Annalen","jee":"Journal of Evolution Equations","jga":"Journal of Geometric Analysis","bjma":"Banach Journal of Mathematical Analysis","aam":"Acta Applicandae Mathematicae","jjiam":"Japan Journal of Industrial and Applied Mathematics","jgeo":"Journal of Geometry","rnt":"Research in Number Theory","coap":"Computational Optimization and Applications","nalg":"Numerical Algorithms","amo":"Applied Mathematics & Optimization","ms":"Mathematical Sciences","jpdoa":"Journal of Pseudo-Differential Operators and Applications","amp":"Analysis and Mathematical Physics","rmsci":"Research in the Mathematical Sciences","bmms":"Bulletin of the Malaysian Mathematical Sciences Society","optl":"Optimization Letters","sva":"Set-Valued and Variational Analysis","ramanujan":"The Ramanujan Journal","afa":"Annals of Functional Analysis","agag":"Annals of Global Analysis and Geometry","rdm":"Ricerche di Matematica","bsmm":"Boletín de la Sociedad Matemática Mexicana","bbms":"Bulletin of the Brazilian Mathematical Society, New Series","rim":"Results in Mathematics","jdde":"Journal of Dynamics and Differential Equations").at(target)}else if mp{"Mathematical Programming"}else if nm{"Numerische Mathematik"}else if ptrf{"Probability Theory and Related Fields"}else if archive{"Archive for Rational Mechanics and Analysis"}else if im{"Inventiones Mathematicae"}else{"Communications in Mathematical Physics"}
  let authors=if named{meta.authors}else{()}
  let s(key)=slots.at(key,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let unit(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(has).dedup()
  let units=authors.map(unit).flatten().dedup()
  let marked=authors.filter(a=>a.at("corresponding",default:false))
  let fallback=authors.find(a=>has(a.at("email",default:"")))
  let contacts=if marked.len()==0 and fallback!=none{(fallback,)}else{marked}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let name-line()={
    if authors.len()>0{
      block(width:100%,below:5pt,authors.map(a=>{
        let marks=unit(a).map(u=>numbering("a",units.position(b=>b==u)+1))
        [#a.name#if marks.len()>0{super(marks.join(","))}#if a in contacts{super("*")}]
      }).join(", "))
      for (i,u) in units.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in contacts{if a.at("email",default:"")!=""{[#a.name: #link("mailto:"+a.email,a.email)];parbreak()}}
      for a in authors{
        if next{
          let fields=("department","location","address").map(k=>a.at(k,default:"")).filter(has).dedup()
          if fields.len()>0{[#a.name: #fields.join(", ")];parbreak()}
        }
        if has(a.at("orcid",default:"")){[#a.name, ORCID: #a.orcid];parbreak()}
      }
    }
  }
  let part(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top,inset:4pt)
  set math.equation(numbering:n=>numbering("(1.1)",calc.max(1,counter(heading).get().first(default:0)),n))
  let body-table(body)=context{
    let start=here()
    counter("sciento-table-note").update(0)
    {
      show footnote:f=>{
        counter("sciento-table-note").step()
        context{let mark=numbering("a",counter("sciento-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<sciento-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<sciento-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<sciento-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  show figure.caption:set text(size:9pt)
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:8pt)
  let lead=if meta.at("review_spacing",default:false){9pt}else{4pt}
  set page(paper:"a4",margin:(x:32mm,y:28mm),numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:if extra{10pt}else{11pt},lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:false),leading:lead,spacing:lead,justify:true)
  set par.line(numbering:"1",numbering-scope:"document",number-align:left) if sva and mode in ("main","complete") and meta.at("sva_line_numbers",default:true)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:14pt,below:7pt,sticky:true)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set heading(numbering:none)
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  show heading.where(level:6):h=>if target in ("mics","dcc"){strong(emph([#h.body. ]))}else{h}
  show heading.where(level:1):it=>{
    if it.numbering!=none {counter(math.equation).update(0)}
    it
  }
  let title-info()={
  if mp and mode in ("main","complete","title") and meta.at("mp_type",default:"article")=="short"{block(text(style:"italic")[Short Communication])}
  if has(meta.title){block(width:100%,below:16pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
  {
    set par(first-line-indent:0pt,justify:false)
    name-line()
  }
    if named{if has(s("source-note")){footnote(numbering:n=>"")[#s("source-note")]};if mp and has(meta.at("prior_publication",default:"")){footnote(numbering:n=>"")[#meta.prior_publication]};if im or archive or (extra and not jee){part("acknowledgements",[Acknowledgements])};if archive or (jnmp and mode!="declarations"){part("author-contributions",[Author contributions])}}else{if has(s("source-note-blind")){footnote(numbering:n=>"")[#s("source-note-blind")]}}
    if target in ("metron","camc","deds") and named and mode!="declarations"{part("funding",[Funding])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){heading(numbering:none)[References];if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:4pt,entry-spacing:5pt,hanging-indent:16pt)}else{s("bib_manual")}}
  let arxiv()=if mp and named and has(meta.at("arxiv_link",default:"")){block([*arXiv:* #meta.arxiv_link])}else if rnt and named and has(meta.at("preprint_link",default:"")){block([*Preprint DOI or link:* #meta.preprint_link])}
  let add-key=if named{"additional-material"}else{"additional-material-blind"}
  let portal()={
    heading(numbering:none)[Submission declaration information]
    let ks=(("Author contributions","author-contributions"),("Competing interests","competing-interests"))
    for (label,k) in ks{let key=if named or (k=="competing-interests" and target not in ("mics","dcc")){k}else{k+"-blind"};part(key,label)}
  }
  if mode=="cover"{title-info();arxiv();if named{part("cover-letter",[Cover letter])};return}
  if mode=="additional"{title-info();block(venue);part(add-key,[Additional review material]);return}
  if mode=="declarations"{
    title-info()
    if pdea or sema or acm or caot or target in ("lmp","metron","jacs-ceramic","mpag","camc","deds","vjm"){
      heading(numbering:none)[Statements and Declarations]
      for (label,k) in (([Funding],"funding"),([Ethics approval],"ethics"),([Consent],"consent"),([Data availability],"data-availability"),([Materials availability],"materials-availability"),([Code availability],"code-availability"),([Author contributions],"author-contributions"),([Competing interests],"competing-interests")){part(if named or k in ("competing-interests","data-availability"){k}else{k+"-blind"},label)}
    }else{portal()}
    return
  }
  if mode=="title"{title-info();if target=="mpag" and named{part("author-contributions",[Author contributions])};return}
  if mode=="supplement"{if extra{block(width:100%,text(size:16pt,weight:"bold",meta.title));name-line()}else{title-info()};block(venue);heading(numbering:none)[Supplementary information];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");part("supplementary-caption",[Supplementary material captions]);refs();return}
  title-info()
  if jnmp and named and authors.len()>0{pagebreak(weak:true);block(width:100%,below:12pt,strong(meta.title))}
  if cms{
    let labels=(("abstract-purpose",[Purpose]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion]))
    let sections=labels.filter(p=>has(s(p.first())))
    if has(s("abstract")) or sections.len()>0{
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");if sections.len()>0{parbreak()}}
      for (k,l) in sections{block(width:100%,[#strong(l): #s(k)])}
    }
  }else{part("abstract",[Abstract])}
  if has(meta.at("msc",default:"")) or (required-msc and not pdea and not sema and not bit and not caot and target!="lmp"){block(below:8pt,[*Mathematics Subject Classification:* #meta.at("msc",default:"")])}
  if meta.keywords_list.len()>0{block(below:8pt,[*Keywords:* #meta.keywords_list.join("; ")])}
  if extra{counter(footnote).update(0)}
  let render-body()=oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let ai()={let k=if named{"ai-declaration"}else{"ai-declaration-blind"};if has(s(k)){heading(level:2,numbering:none)[AI use declaration];s(k);parbreak()}}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};x}
    if stop==none{ai()}
  },levels:if target in ("jacs-ceramic","mics","dcc"){(4,5,6)}else{(4,5)})
  render-body()
  s("figures");s("tables")
  if named and not im and not archive and not extra{part("acknowledgements",[Acknowledgements])}
  part("notes",[Additional notes])
  let declarations()=if has(s("body")) or has(s("abstract")){
    heading(numbering:none)[Statements and Declarations]
    let decls=if amo{(("Funding","funding"),("Competing Interests","competing-interests"),("Author Contributions","author-contributions"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"))}else{(("Funding","funding"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("Author contributions","author-contributions"),("Competing interests","competing-interests"))}
    for (title,k) in decls{
      let key=if named or (k in ("competing-interests","data-availability") and target not in ("mics","dcc")){k}else{k+"-blind"}
      if (not (target in ("metron","camc","deds") and named and k=="funding")) and (not ((archive or jnmp) and named and k=="author-contributions")) and (not portal-target or k not in ("author-contributions","competing-interests")) and (has(s(key)) or k=="competing-interests" or (target not in ("metron","jacs-ceramic","camc","vjm") and not caot and not acm and not sema and not bit and not pdea and not annali and not cms and not im and not nm and not bjma and not amo and not ms and not bmms and not afa and not rdm and not bsmm and k=="data-availability") or (mp and k=="materials-availability") or ((amo or sva) and k=="funding")){heading(level:2,numbering:none,title);s(key);parbreak()}
    }
  }
  if not amo and not ajm{declarations()}
  if has(s("appendix")){
    if pdea or acm or caot or target in ("lmp","metron","jacs-ceramic","mpag","camc","deds","mics","vjm","dcc"){
      let a=s("appendix")
      let nodes=a.at("children",default:(a,))
      let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).depth==1)
      for i in range(calc.max(1,cuts.len())){
        let letter=numbering("A",i+1)
        let first=if i==0{0}else{cuts.at(i)}
        counter(heading).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:14pt,below:7pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          if cuts.len()==0{heading(level:1)[Appendix]}
          oni-run-in-headings(nodes.slice(first,cuts.at(i+1,default:nodes.len())).join(),levels:if target in ("jacs-ceramic","mics","dcc"){(4,5,6)}else{(4,5)})
        }
      }
    }else{
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      set math.equation(numbering:n=>numbering("(A.1)",calc.max(1,counter(heading).get().first(default:0)),n))
      oni-run-in-headings(s("appendix"),levels:if target in ("jacs-ceramic","mics","dcc"){(4,5,6)}else{(4,5)})
    }
  }
  if jee and named{part("acknowledgements",[Acknowledgements])}
  refs()
  if amo or ajm{declarations()}
  if portal-target and (has(s(if named or target not in ("mics","dcc"){"competing-interests"}else{"competing-interests-blind"})) or has(s(if named{"author-contributions"}else{"author-contributions-blind"}))){
    if mode=="complete"{portal()}else if not sva{block([Author contributions and competing interests are supplied through the submission system.])}
  }
  if (mp or rnt) and named and ((mp and has(meta.at("arxiv_link",default:""))) or (rnt and has(meta.at("preprint_link",default:""))) or has(s("cover-letter"))){
    if mode=="complete"{arxiv();part("cover-letter",[Cover letter])}else{block(if rnt{[Preprint information and cover letter are supplied separately.]}else{[The arXiv link and cover letter accompany the submission separately.]})}
  }else if named and has(s("cover-letter")){if mode=="complete"{part("cover-letter",[Cover letter])}else if not sva{block([The cover letter accompanies the submission separately.])}}
  if has(s(add-key)){if mode=="complete"{part(add-key,[Additional review material])}else{block([Additional review material is supplied separately.])}}
  part("figure-legends",[Figure legends]);part("table-legends",[Table legends])
  if jgo or not extra or mode!="complete" or not has(s("supplement")){part("supplementary-caption",[Supplementary material captions])}
  if has(s("supplement")){if mode=="complete"{if extra{
    pagebreak(weak:true)
    block(width:100%,text(size:16pt,weight:"bold",meta.title));name-line();block(venue);heading(numbering:none)[Supplementary information]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("supplement");if not jgo{part("supplementary-caption",[Supplementary material captions])}
  }else{part("supplement",[Supplementary information])}}else{block([Supplementary information is supplied separately.])}}
}