#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let val(k)=meta.at(k,default:"")
  let has(k)=k in slots and slots.at(k)!=[]
  let people=if blind{()}else{meta.authors}
  let cn=[电　波　科　学　学　报]
  let en=[CHINESE JOURNAL OF RADIO SCIENCE]
  let hei=latin-serif.slice(0,-2)+zh-sans
  let fmt(x,n:10.5pt,f:zh-serif,b:false)=text([#x],font:f,size:n,weight:if b{"bold"}else{"regular"})
  let middle(x)=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
    x
  })
  let note(x,n:10.5pt,f:zh-serif)=block(width:100%,{
    set align(left)
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:true)
    fmt(x,n:n,f:f)
  })
  let registry=meta.at("affiliations",default:())
  let units-for(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(x=>x!="").dedup()
  let units=people.map(units-for).flatten().dedup()
  let labels(u)=if units.len()>1{str(units.position(x=>x==u)+1)+". "}else{""}
  let english(a)=a.at("name_en",default:"")
  let corr=people.find(a=>a.at("corresponding",default:false)==true)
  let authors(e:false)={
    let aa=people.filter(a=>not e or english(a)!="")
    if aa.len()>0{middle(fmt(aa.map(a=>{
      let numbered=units-for(a).map(x=>str(units.position(y=>x==y)+1))
      [#(if e{english(a)}else{a.name})#if (units.len()>1 and numbered.len()>0) or a==corr{
        super(numbered.join(",")+(if a==corr{"*"}else{""}))
      }]
    }).join([　]),n:if e{10.5pt}else{12pt},f:if e{latin-serif}else{zh-kai},b:e))}
    let localized=units.map(u=>{
      if not e{labels(u)+u}else{
        let r=registry.find(a=>not repr(a).starts-with("\"") and a.at("name",default:"")==u)
        let via=people.map(a=>a.at("affiliation_list",default:())).flatten().find(v=>v.at("name",default:"")==u and v.at("name_en",default:"")!="")
        let y=if r!=none and r.at("name_en",default:"")!=""{r.name_en}else if via!=none{via.name_en}else{""}
        if y==""{""}else{labels(u)+y}
      }
    }).filter(y=>y!="")
    if localized.len()>0{
      v(2pt)
      middle(fmt([(#localized.join(if e{"; "}else{"；"}))],n:9pt,f:if e{latin-serif}else{zh-serif}))
    }
  }
  let header=context{
    let pg=here().page()
    let first=people.first(default:none)
    let c=if pg==1 or calc.even(pg){cn}else if first==none{meta.title}else{[#first.name#if people.len()>1{[，等]}：#meta.title]}
    middle(fmt(c,n:9pt))
    if pg==1{middle(fmt(en,n:9pt,f:latin-serif))}
    v(1pt);line(length:100%,stroke:.5pt)
  }
  let foot=if not blind{
    let dates=(("received",[收稿日期：]),("revised",[修回日期：])).filter(((k,l))=>val(k)!="")
    let active=corr!=none and corr.at("email",default:"")!=""
    if dates.len()>0 or active or val("funding")!="" or val("funding_en")!=""{
      set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:0pt)
      set text(size:8pt)
      line(length:40mm,stroke:.45pt)
      if dates.len()>0{dates.map(((k,l))=>[#l#val(k)]).join([　]);linebreak()}
      if val("funding")!=""{[资助项目：#val("funding")];linebreak()}
      if val("funding_en")!=""{[Foundation Items: #val("funding_en")];linebreak()}
      if active{[#text("*")通信作者：#corr.name　E-mail: #corr.email];linebreak()
        if english(corr)!=""{[Corresponding Author: #english(corr)　E-mail: #corr.email]}}
    }
  }
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(top:20mm,bottom:18.5mm,left:20mm,right:20mm),
    header:header,header-ascent:2mm,footer:none,columns:2)
  set columns(gutter:8mm)
  set text(font:zh-serif,size:10.5pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:2em,justify:true,leading:5pt,spacing:5pt)
  let title(x,e:false)=block(width:100%,sticky:true,above:7pt,below:6pt,middle(fmt(x,n:if e{14pt}else{22pt},f:if e{latin-serif}else{hei},b:true)))
  place(top+center,scope:"parent",float:true,clearance:5pt,block(width:100%,{
    set align(left)
    v(6pt);title(meta.title)
    if people.len()>0{authors();v(5pt)}
    if has("abstract"){note([#fmt([摘　要],f:hei,b:true)　#slots.abstract],f:zh-kai)}
    if meta.keywords_list.len()>0{note([#fmt([关键词],f:hei,b:true)　#meta.keywords_list.join("；")],f:zh-fangsong)}
    let class=(("class_code",[中图分类号]),("doc_code",[文献标志码])).filter(((k,l))=>val(k)!="")
    if class.len()>0{note(class.map(((k,l))=>[#fmt(l,f:hei,b:true)　#val(k)]).join([　　　]),f:zh-fangsong)}
    if not blind and val("doi")!=""{note([#strong[DOI]　#val("doi")])}
    if val("title_en")!=""{title(val("title_en"),e:true)}
    if people.len()>0{authors(e:true);v(3pt)}
    if has("abstract-en"){note([#strong[Abstract]　#slots.at("abstract-en")],f:latin-serif)}
    if meta.keywords_en_list.len()>0{note([#strong[Keywords]　#meta.keywords_en_list.join("; ")],f:latin-serif)}
  }))
  if foot!=[]{place(bottom+left,scope:"parent",float:true,clearance:4pt,block(width:100%,foot))}
  let heading-parts=(slots.at("body",default:[]),slots.at("appendix",default:[])).filter(x=>x!=none).map(x=>if x.has("children"){x.children}else{(x,)}).flatten()
  let first-heading=heading-parts.find(x=>x.func()==heading and x.depth==1)
  let intro=first-heading!=none and first-heading.body==[引言]
  let hn(..xs)={
    let ns=xs.pos()
    let k=ns.first() - if intro {1}else{0}
    ((k,)+ns.slice(1)).map(str).join(".")
  }
  set heading(numbering:hn)
  show heading:it=>{
    let level=it.level
    let n=if level==1{14pt}else{10.5pt}
    let numeral=if it.numbering==none{[]}else{
      context fmt([#numbering(it.numbering,..counter(heading).at(it.location()))#h(.75em)],n:n,f:hei,b:true)
    }
    set par(first-line-indent:0pt,justify:false)
    block(sticky:true,above:if level==1{11pt}else{6pt},below:4pt,
      numeral + fmt(it.body,n:n,f:if level==1{zh-serif}else if level==2{hei}else{zh-kai},b:level==2))
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  let im=figure.where(kind:image)
  let tb=figure.where(kind:table)
  show im:set figure(supplement:[图])
  show tb:set figure(supplement:[表])
  show tb:set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt)
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt,font:hei,weight:"bold")
  set figure.caption(separator:h(.65em))
  set table(stroke:none,inset:(x:1.8pt,y:2.3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3pt)
  show tb:f=>{
    show table:t=>{
      let hd=t.children.at(0,default:none)
      if hd!=none and hd.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let n=t.columns.len()
        table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.45pt)),
          ..t.children.slice(1),table.hline(stroke:.75pt))
      }else{t}
    }
    f
  }
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  v(6pt)
  {
    slots.body
    if not blind and has("acknowledgements"){heading([致谢],numbering:none);slots.acknowledgements}
    if slots.bibliography!=none and slots.bibliography!=[]{
      heading([参考文献：],numbering:none)
      render-bib(slots.bibliography,size:9pt,leading:4pt,entry-spacing:1.5pt)
    }
    if has("appendix"){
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
    if not blind and has("biography"){
      heading([作者简介],numbering:none)
      show im:f=>f.body
      show image:x=>box(width:25mm,height:35mm,align(center+horizon,x))
      set text(size:9pt)
      slots.biography
    }
    if val("innovation_summary")!=""{
      heading([文章创新性说明及最新发展动态：],numbering:none)
      val("innovation_summary")
    }
  }
}
