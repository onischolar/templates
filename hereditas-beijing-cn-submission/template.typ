#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if b{""}else{g(k)}
  let au=if b{()}else{meta.authors}
  let uni=au.map(a=>a.at("affiliation",default:"")).filter(u=>u!="").dedup()
  let en=latin-serif
  let cn=en+zh-serif
  let hei=latin-sans+zh-sans
  let lines(c,n:10.5pt,step:12.6pt,f:cn,bold:false,ital:false,ind:0pt,just:false)=block(width:100%,{
    set text(font:f,size:n,weight:if bold{"bold"}else{"regular"},style:if ital{"italic"}else{"normal"},top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:(amount:ind,all:true),leading:step - n,spacing:step - n,justify:just)
    c
  })
  let people(english:false)=au.enumerate().map(((i,a))=>{
    let strg=if english{p("authors_en").split("\n").at(i,default:"")}else{a.name}
    let af=a.at("affiliation",default:"")
    if strg==""{[]}else{[#strg#if af!="" and uni.len()>1{super(str(uni.position(u=>u==af) + 1))}]}
  }).filter(a=>a!=[]).join(if english{[, ]}else{[，]})
  let units(english:false)=uni.enumerate().map(((i,u))=>{
    let v=if english{p("affiliations_en").split("\n").at(i,default:"")}else{u}
    if v==""{[]}else{[#if uni.len()>1{[#(i + 1). ]}#v]}
  }).filter(u=>u!=[]).join(if english{[; ]}else{[；]})
  let head=context {
    let page-no=here().page()
    let middle=[Hereditas (Beijing)]
    set text(font:en,size:9pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    if page-no==1 {grid(columns:(1fr,auto),middle,[www.chinagene.cn])}
    else if calc.even(page-no){grid(columns:(1fr,auto,1fr),str(page-no),middle,[])}
    else{grid(columns:(1fr,auto,1fr),[],middle,align(right,str(page-no)))}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(width:570.95pt,height:781.05pt,margin:(left:44.25pt,right:44.25pt,top:90.7pt,bottom:22.7pt),header:head,header-ascent:17pt,footer:none)
  set text(font:cn,lang:meta.lang_code,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:2.1pt,spacing:2.1pt,justify:true)
  v(26pt);lines(meta.title,n:22pt,step:27.5pt,bold:true)
  let names=people()
  if names!=none and names!=[]{v(15pt);lines(names,n:14pt,step:17pt)}
  let affiliations=units()
  if affiliations!=none and affiliations!=[]{v(8pt);lines(affiliations,n:8.5pt,step:10.75pt)}
  let attrs=("author_bio":"作者简介","correspondence":"通讯作者")
  if p("funding")!="" or p("funding_en")!="" or p("author_bio")!="" or p("correspondence")!="" or p("co_first")!=""{
    let foot={
      if p("funding")!="" or p("funding_en")!=""{
        lines([基金项目：#p("funding")#if p("funding_en")!=""{[ \[Supported by #p("funding_en")\]]}],n:9pt,step:11.3pt)
      }
      for (k,label) in attrs{
        for (idx,info) in p(k).split("\n").filter(x=>x!="").enumerate(){
          lines([#if idx==0{[#label：]}#info],n:9pt,step:11.3pt)
        }
      }
      if p("co_first")!=""{lines(p("co_first"),n:9pt,step:11.3pt)}
    }
    place(bottom,float:true,clearance:6pt,block(width:100%,{line(length:34%,stroke:.45pt);v(3pt);foot}))
  }
  v(10pt)
  block(width:100%,inset:(right:34pt),{
    if "abstract" in slots{lines([#text([摘要:],font:hei) #slots.abstract],n:9pt,step:16.5pt,just:true)}
    if meta.keywords_list.len()>0{v(4pt);lines([#text([关键词:],font:hei) #meta.keywords_list.join("; ")],n:9pt,step:16.5pt)}
    if g("title_en")!=""{v(32pt);block(sticky:true,lines(g("title_en"),n:16pt,step:20pt,f:en,bold:true))}
    let who=people(english:true)
    if who!=none and who!=[]{v(15pt);lines(who,n:12pt,step:15.5pt,f:en)}
    let where=units(english:true)
    if where!=none and where!=[]{v(8pt);lines(where,n:8pt,step:10.4pt,f:en,ital:true)}
    if "abstract-en" in slots{v(10pt);lines([#strong[Abstract:] #slots.at("abstract-en")],n:9pt,step:16.5pt,f:en,just:true)}
    if meta.keywords_en_list.len()>0{v(4pt);lines([#strong[Keywords:] #meta.keywords_en_list.join("; ")],n:9pt,step:16.5pt,f:en)}
  })
  v(23pt)
  set heading(numbering:"1.1")
  show heading: hx=>context{
    let d=hx.level
    let num=if hx.numbering==none{[]}else{[#numbering(hx.numbering,..counter(heading).at(hx.location()))#h(.66em)]}
    block(sticky:true,width:100%,above:if d==1{15pt}else if d==2{6pt}else{8pt},below:if d==1{15pt}else{8pt},
      lines(num+hx.body,n:if d==1{12pt}else{10.5pt},step:if d==1{14.4pt}else{12.6pt},bold:d<=2))
  }
  set figure.caption(separator:h(.6em))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  let pairs(k,n:2)=g(k).split("\n").map(x=>x.split("｜")).filter(x=>x.len()==n)
  let figs=pairs("figures_en");let tbls=pairs("tables_en")
  let fn=pairs("figure_notes");let tn=pairs("table_notes")
  let show-note(o,n,f:cn)=if o!=none and o.last()!=""{lines(o.last(),n:n,step:11.1pt,f:f)}
  show figure:f=>{
    show figure.caption:c=>context{
      let n=if f.numbering==none{""}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      let item=(if f.kind==table{tbls}else{figs}).find(x=>x.first()==n)
      let lead=if n==""{[]}else{[#c.supplement#n#h(.6em)]}
      lines(lead+c.body,bold:true)
      if item!=none and item.last()!=""{lines([#(if f.kind==table{[Table]}else{[Fig.]}) #n#h(.6em)#item.last()],f:en,bold:true)}
      if f.kind==image{show-note(fn.find(x=>x.first()==n),9pt)}
    }
    if f.kind==table{
      context{
        let n=if f.numbering==none{""}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let c=f+show-note(tn.find(x=>x.first()==n),9pt)
        if measure(c,width:482.45pt).height < 295pt{block(breakable:false,c)}else{c}
      }
    }else{f}
  }
  show table:set text(size:9pt,font:cn)
  show table:set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt)
  show math.equation.where(block:true):set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:9pt,font:cn)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.3pt,spacing:2.3pt)
  show regex("[!-~]{48,}"):x=>x.text.clusters().chunks(10).map(a=>a.join("")).join(sym.zws)
  slots.body
  if not b and "acknowledgements" in slots{v(20pt);lines([#strong[致谢：]#slots.acknowledgements],n:9pt,step:11.3pt)}
  if "appendix" in slots{v(6pt);block(sticky:true,lines([附录：],bold:true));slots.appendix}
  let bib=slots.at("bib_entries",default:())
  let bilingual=pairs("reference_pairs",n:3)
  if bib.len()>0{
    v(20pt);block(sticky:true,lines([参考文献（References）：],bold:true));v(10pt)
    set text(size:9pt)
    oni-bib-default(entries:bib.map(e=>{
      let pair=bilingual.find(q=>q.first()==e.key)
      if e.lang=="zh" and pair!=none and pair.at(1)!="" and pair.last()!=""{
        e.insert("body",[#text(pair.at(1),font:en)#linebreak()#pair.last()])
      }
      e
    }),leading:2.3pt,entry-spacing:2.3pt)
  }
}
