#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("conflicts","anonymous_conflicts"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  show:oni-academic-defaults
  show: oni-caption-en-above
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=all.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let num(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(num)
    if ok(name){[#name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(ok).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let items=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#num(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if items.len()>0{[(#items.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,size:14pt,font:zh-serif,weight:"regular",pos:left,above:14pt,below:14pt,sticky:false)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:28pt-size,spacing:14pt,justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:14pt,lang:"zh",top-edge:14pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:14pt,spacing:14pt,justify:true)
  let cats=(research:"论著",review:"综述",case:"病例报告",method:"技术方法",short:"研究简报",difficult_case:"疑难病例分析",other:"")
  let kind=meta.at("article_type",default:"research")
  let late-english=kind in ("review","case")
  let structured=kind in ("research","method","short")
  if ok(cats.at(g("article_type"),default:"")){row(cats.at(g("article_type")),font:zh-strong,pos:right,sticky:true)}
  row(meta.title,size:18pt,font:zh-strong,weight:"bold",below:8pt,sticky:true)
  row(names(),sticky:true)
  row(addresses(),below:8pt)
  let abstract(en:false)={
    let raw=s(if en{"abstract-en"}else{"abstract"})
    let labs=if en{([Objective],[Methods],[Results],[Conclusion])}else{([目的],[方法],[结果],[结论])}
    let keys=("objective","methods","results","conclusions")
    let pieces=keys.enumerate().map(((i,k))=>{let v=s((if en{"abstract-en-"}else{"abstract-"})+k);if ok(v){if structured{[#strong(labs.at(i)) #v]}else{v}}}).filter(ok)
    if ok(raw) or pieces.len()>0{
      row({strong(if en{[ABSTRACT ]}else{[\[摘　要\] ]});raw;if pieces.len()>0{if ok(raw){parbreak()};pieces.join(if structured{parbreak()}else{[ ]})}},font:if en{latin-serif}else{zh-serif})
    }
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{row([#strong(if en{[KEY WORDS ]}else{[\[关键词\] ]}) #kw.join(if en{"; "}else{"；"})],font:if en{latin-serif}else{zh-serif})}
  }
  let english-front()={
    row(g("title_en"),size:14pt,font:latin-serif,weight:"bold",above:10pt,sticky:true)
    row(names(en:true),font:latin-serif,sticky:true)
    row(addresses(en:true),font:latin-serif,below:8pt)
    abstract(en:true)
  }
  abstract()
  if ok(g("clc")){row([#strong[\[中图分类号\]] #g("clc")])}
  if not late-english{english-front()}
  if not meta.is_blind{
    if ok(g("funding")){row([#strong[基金项目：]#g("funding")])}
    if ok(g("funding_en")){row([Supported by #g("funding_en")],font:latin-serif)}
    let corr=authors.filter(a=>a.at("corresponding",default:false))
    if corr.len()==0{let first=authors.find(a=>ok(a.at("email",default:"")));if first!=none{corr=(first,)}}
    let emails=corr.map(a=>[#a.name#if ok(a.at("email",default:"")){[，E-mail: #a.email]}]).join([；])
    let contact=if ok(g("corresponding")){g("corresponding")}else{emails}
    if ok(contact){row([#strong[通信作者：]#contact])}
  }
  v(12pt)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false)
  show heading:set block(above:12pt,below:12pt,sticky:true)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(gap:6pt,placement:none)
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table:set text(size:12pt)
  show table:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  if ok(s("body")){s("body")}
  if late-english{english-front()}
  if ok(s("figures")){s("figures")}
  if ok(s("tables")){s("tables")}
  if ok(s("appendix")){
    let appendix-content = s("appendix")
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
  if not meta.is_blind and ok(s("acknowledgements")){row([（志谢：#s("acknowledgements")）],above:12pt)}
  if ok(g("conflicts")) or (not meta.is_blind and ok(s("body"))){row([#strong[利益冲突]　#g("conflicts")],above:6pt)}
  let contrib=if meta.is_blind{g("contribution_blind")}else{g("contribution")}
  if ok(contrib) or (not meta.is_blind and ok(s("body"))){row([#strong[作者贡献声明]　#contrib],above:6pt)}
  if ok(s("bibliography")) or ok(s("bib_manual")) or slots.at("bib_entries",default:()).len()>0{
    row([参考文献],font:zh-strong,weight:"bold",above:12pt,sticky:true)
    if ok(s("bibliography")){render-bib(s("bibliography"),size:14pt,leading:14pt,hanging-indent:2em)}else{s("bib_manual")}
  }
}
