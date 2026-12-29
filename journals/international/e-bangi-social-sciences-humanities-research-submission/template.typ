#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let ms=meta.lang_code=="ms"
  let l(a,b)=if ms{a}else{b}
  let combine(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let mode=m("export_mode",d:"main")
  let institutions=authors.map(a=>a.affiliation_list.map(u=>u.name)).flatten().filter(has).dedup()
  let affs(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults.with(quote-inset:(left:12.7mm))
  show:oni-figures.with(layout:p=>{
    oni-figure-layout(p)
    v(7pt)
  })
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12.7mm,all:false),leading:1.8pt,spacing:1.8pt,justify:true)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:13.8pt,below:13.8pt)
  show heading:set text(size:12pt,weight:"bold")
  set page(paper:"a4",margin:10mm,header-ascent:20%,footer-descent:20%,header:context{
    set text(size:8pt)
    set par(first-line-indent:0pt,justify:false)
    if counter(page).get().first()==1{align(right,[ISSN: 1823-884x])}
    else{[#emph[e-Bangi: Journal of Social Sciences & Humanities] #h(1fr)#counter(page).display("1")]}
  },footer:context{
    if counter(page).get().first()==1{
      set text(size:8pt)
      set par(first-line-indent:0pt,justify:false)
      [#emph[e-Bangi: Journal of Social Sciences & Humanities]#h(1fr) #text("https://ejournal.ukm.my/ebangi")]
    }
  })
  show heading.where(level:1):h=>block(width:100%,sticky:true,above:13.8pt,below:13.8pt,align(center,strong(h.body)))
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  let nc=counter("ebangi-note")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    nc.step()
    context{
      let i=nc.get().first()
      [#metadata((index:i,body:f.body))<ebangi-note>#link(label("ebangi-note-"+str(i)),super(str(i)))]
    }
  }
  let title(t,size:16pt)=if has(t){block(width:100%,sticky:true,below:9pt,align(center,text(size:size,weight:"bold",t)))}
  let people(details:false)=if named and authors.len()>0{
    block(width:100%,above:6pt,below:6pt,align(center,{
      set par(first-line-indent:0pt,justify:false)
      for (i,a) in authors.enumerate(){
        if i>0{if i==authors.len()-1{l([ dan ],[ & ])}else{[, ]}}
        a.name
        let nums=affs(a).map(x=>str(institutions.position(y=>y==x)+1))
        if nums.len()>0{super(nums.join(","))}
        if a.at("corresponding",default:false){super("*")}
      }
      parbreak()
      for (i,u) in institutions.enumerate(){block(width:100%,above:0pt,below:2pt,[#super(str(i+1))#u])}
      let cor=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
      if cor.len()>0{block(width:100%,above:6pt,below:2pt,emph([#l([Pengarang Koresponden],[Correspondence]): #cor.map(a=>a.name+" ("+a.email+")").join("; ")]))}
      if details{
        for a in authors{
          if has(a.at("email",default:"")){block(width:100%,above:2pt,below:2pt,[#a.name: #a.email])}
        }
      }
    }))
  }
  let type-name=m("article_type",d:"research")
  let names=(research:l([Makalah Penyelidikan],[Original Research Article]),review:l([Makalah Ulasan],[Review Article]),systematic:l([Ulasan Sistematik],[Systematic Review]),meta:l([Meta-analisis],[Meta-analysis]),method:l([Makalah Metodologi],[Methodological Article]))
  if mode=="title-page" or (mode=="complete" and named){
    title(meta.title)
    people(details:true)
    if named{
      for k in ("contact-details","author-bio"){if has(s(k)){block(width:100%,above:9pt,s(k))}}
    }
    if mode=="title-page" or not ("abstract","abstract-en","abstract-ms","body","bibliography","appendix","supplementary-materials").any(k=>has(s(k))){return}
    pagebreak(weak:true)
  }
  if has(meta.title){block(width:100%,below:9pt,emph(names.at(type-name,default:names.research)))}
  title(meta.title)
  if has(m("title_other")){block(width:100%,below:9pt,align(center,emph([(#m("title_other"))])))}
  if mode=="main"{
    people()
    if named and ("contact-details","author-bio").any(k=>has(s(k))){
      block(width:100%,above:6pt,below:6pt,text(size:10pt,l(
        [Maklumat hubungan tambahan dan biodata disediakan dalam fail Muka Hadapan.],
        [Additional contact information and author biographies are included in the separate cover page.],
      )))
    }
  }
  let keys=meta.keywords_list.join("; ")
  let abs(c,k,lab,kw)=if has(c) or has(k){
    set par(first-line-indent:0pt,justify:true)
    if has(c){block(width:100%,above:12pt,below:4pt,[#strong(lab) #c])}
    if has(k){block(width:100%,above:10pt,below:8pt,[#strong(emph(kw)) #k])}
  }
  let english=if ms{s("abstract-en")}else{combine(s("abstract"),s("abstract-en"))}
  let malay=if ms{combine(s("abstract"),s("abstract-ms"))}else{s("abstract-ms")}
  if ms{abs(malay,keys,[Abstrak.],[Kata kunci.]);abs(english,m("keywords_other"),[Abstract.],[Keywords.])}
  else{abs(english,keys,[Abstract.],[Keywords.]);abs(malay,m("keywords_other"),[Abstrak.],[Kata kunci.])}
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:l([Rajah],[Figure]))
  show figure.where(kind:table):set figure(supplement:l([Jadual],[Table]))
  show figure.caption:c=>context block(width:100%,sticky:c.kind==table,above:6pt,below:6pt,align(center,[
    #[#c.supplement #if c.numbering!=none{[#c.counter.display(c.numbering).]}] #c.body
  ]))
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  set math.equation(numbering:"(1)")
  set footnote(numbering:"1")
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  for k in ("body","figures","tables"){if has(s(k)){s(k);parbreak()}}
  if named{
    let a=(s("acknowledgements"),s("funding")).filter(has)
    block(width:100%,above:13.8pt,[#strong(l([Penghargaan:],[Acknowledgement:])) #a.join(parbreak())])
  }
  let consent=if named{s("consent")}else{s("consent-blind")}
  if has(consent){block(width:100%,above:13.8pt,[#strong(l([Kenyataan Persetujuan Termaklum:],[Informed Consent Statement:])) #consent])}
  let data=s("data-availability")
  if has(data){block(width:100%,above:13.8pt,[#strong(l([Kesediaan Data:],[Data Availability:])) #data])}
  let co=if named{s("competing-interests")}else{s("competing-interests-blind")}
  block(width:100%,above:13.8pt,[#strong(l([Konflik Kepentingan:],[Conflicts of Interest:])) #if has(co){co}])
  context{
    let entries=query(<ebangi-note>).map(e=>e.value)
    if entries.len()>0 or has(s("notes")){
      heading(numbering:none,l([Nota Akhir],[Endnotes]))
      for e in entries{block(width:100%,[#metadata(none)#label("ebangi-note-"+str(e.index))#super(str(e.index)) #e.body])}
      if has(s("notes")){s("notes")}
    }
  }
  if has(s("bibliography")){
    heading(numbering:none,l([Rujukan],[References]))
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:12.7mm)
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[#l([Lampiran],[Appendix]) #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:l([Lampiran],[Appendix]))
    show heading.where(level:1):h=>context{
      pagebreak(weak:true)
      block(width:100%,sticky:true,above:13.8pt,below:13.8pt,strong([#counter(heading).display(h.numbering). #h.body]))
    }
    let part(run)=if run.len()>0{context{
      let a=numbering("A",calc.max(1,counter(heading).get().first()))
      set figure(numbering:n=>a+str(n))
      set math.equation(numbering:n=>[(#a#n)])
      run.join()
    }}
    let parts=s("appendix").at("children",default:(s("appendix"),))
    let run=()
    if not parts.any(x=>x.func()==heading and x.depth==1){heading[ ]}
    for x in parts{
      if x.func()==heading and x.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        x
      }else{run.push(x)}
    }
    part(run)
  }
  if has(s("supplementary-materials")){heading(numbering:none,l([Bahan Tambahan],[Supplementary Materials]));s("supplementary-materials")}
}
