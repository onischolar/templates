#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if b{""}else{g(k)}
  let au=if b{()}else{meta.authors}
  let unit-list(a)=a.affiliation_list.map(u=>u.name).filter(x=>x!="")
  let uni=au.map(unit-list).flatten().dedup()
  let registry=au.map(a=>a.affiliation_list).flatten()
  let en-unit(u,fallback)={let a=registry.find(x=>x.name==u and x.at("name_en",default:"")!="");if a==none{fallback}else{a.name_en}}
  let en=latin-serif
  let cn=en+zh-serif
  let hei=latin-sans+zh-sans
  let lines(c,n:10.5pt,step:12.6pt,f:cn,bold:false,ital:false,ind:0pt,just:false)=block(width:100%,{
    set text(font:f,size:n,weight:if bold{"bold"}else{"regular"},style:if ital{"italic"}else{"normal"},top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:(amount:ind,all:true),leading:step - n,spacing:step - n,justify:just)
    c
  })
  let people(english:false)=au.enumerate().map(((i,a))=>{
    let strg=if english{if a.at("name_en",default:"")!=""{a.name_en}else{p("authors_en").split("\n").at(i,default:"")}}else{a.name}
    let af=unit-list(a)
    if strg==""{[]}else{[#strg#if af.len()>0 and uni.len()>1{super(af.dedup().map(x=>str(uni.position(u=>u==x)+1)).join(","))}]}
  }).filter(a=>a!=[]).join(if english{[, ]}else{[，]})
  let units(english:false)=uni.enumerate().map(((i,u))=>{
    let v=if english{en-unit(u,p("affiliations_en").split("\n").at(i,default:""))}else{u}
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
  set table(stroke:(_,y)=>(top:if y==0{.9pt},bottom:if y==0{.5pt}))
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
  show figure:f=>context{
    let number=if f.numbering==none{""}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
    let extra=if f.kind==image{fn.find(x=>x.first()==number)}else{none}
    let notes=show-note(extra,9pt)
    show figure.caption:c=>context{
      let n=if f.numbering==none{""}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      let item=(if f.kind==table{tbls}else{figs}).find(x=>x.first()==n)
      let lead=if n==""{[]}else{[#c.supplement#n#h(.6em)]}
      lines(lead+c.body,bold:true)
      if item!=none and item.last()!=""{lines([#(if f.kind==table{[Table]}else{[Fig.]}) #n#h(.6em)#item.last()],f:en,bold:true)}
    }
    if f.kind==table{
      context{
        let n=if f.numbering==none{""}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let c=f+show-note(tn.find(x=>x.first()==n),9pt)
        if measure(c,width:482.45pt).height < 295pt{block(breakable:false,c)}else{c}
      }
    }else{
      let gap=text.size+par.leading
      if f.placement==none{
        block(width:100%,above:gap,below:gap,{
          if extra==none{f}else{block(width:100%,sticky:true,f);notes}
        })
      }else{
        set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()))
        if extra==none{f}else{block(width:100%,sticky:true,f);notes}
      }

    }
  }
  show table:set text(size:9pt,font:cn)
  show table:set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt)
  show math.equation.where(block:true):set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:9pt,font:cn)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.3pt,spacing:2.3pt)
  show regex("[!-~]{48,}"):x=>x.text.clusters().chunks(10).map(a=>a.join("")).join(sym.zws)
  slots.body
  if not b and "acknowledgements" in slots{v(20pt);lines([#strong[致谢：]#slots.acknowledgements],n:9pt,step:11.3pt)}
  if "appendix" in slots{
    let appendix-content = slots.appendix
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  let bib=slots.at("bib_entries",default:())
  let bilingual=pairs("reference_pairs",n:3)
  if slots.at("bibliography",default:none) not in (none,[],[ ]) {
    v(20pt);block(sticky:true,lines([参考文献（References）：],bold:true));v(10pt)
    set text(size:9pt)
    {render-bib(slots.at("bib_manual",default:none),leading:4.2pt,entry-spacing:4.2pt);if bib.len()>0{oni-bib-default(entries:bib.map(e=>{
      let pair=bilingual.find(q=>q.first()==e.key)
      if e.lang=="zh" and pair!=none and pair.at(1)!="" and pair.last()!=""{
        e.insert("body",[#text(pair.at(1),font:en)#linebreak()#pair.last()])
      }
      e
    }),leading:2.3pt,entry-spacing:2.3pt)}}
  }
}
